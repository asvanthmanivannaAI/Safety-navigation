"""
Emergency SOS Management Service (Stage 8 / Phase 3 Stage 1 Step 4).
Handles consent-verified SOS alert preparation, Google Maps link formatting,
honest delivery status reporting (demo_only / pending / sent / failed),
and persistent storage via SQLAlchemy 2.x (with in-memory fallback when
DATABASE_URL is not configured) without false claims of carrier/police dispatch.
"""
from datetime import datetime, timezone
import os
from typing import Dict, Optional
import uuid

from sqlalchemy import delete, inspect, select
from sqlalchemy.orm import Session, selectinload

from app.models.sos import (
    SosAlert as SosAlertModel,
    SosContactStatusRecord,
)
from app.models.user_data import EmergencyEventRecord
from app.schemas.sos import (
    SosAlertResponse,
    SosContactStatus,
    SosGatewayStatusResponse,
    SosLocationSchema,
    SosTriggerRequest,
)


HONEST_DEMO_NOTICE = (
    "Demo Only: Alert recorded on SafeRoute backend. No live SMS carrier gateway is configured; "
    "SMS messages were NOT sent automatically. Police/112 emergency services are NOT notified automatically. "
    "Use 'Open Device SMS' or 'Share Alert' to notify trusted contacts directly, or dial 112 in immediate danger."
)

NO_AUTO_POLICE_NOTICE = (
    "SafeRoute does not integrate directly with police or national emergency call centers. "
    "Dial 112 directly if you require immediate emergency response."
)


def _ensure_utc(dt: datetime) -> datetime:
    """Normalizes naive datetimes (e.g. from SQLite) to UTC-aware datetimes."""
    if dt.tzinfo is None:
        return dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def _point_ewkt(location: Optional[SosLocationSchema]) -> Optional[str]:
    if location is None:
        return None
    return f"SRID=4326;POINT({location.longitude} {location.latitude})"


class SosService:
    """Session-backed repository and business logic for Stage 8 SOS alerts."""

    _alerts: Dict[str, SosAlertResponse] = {}
    _alert_owners: Dict[str, Optional[str]] = {}

    @classmethod
    def clear_alerts(cls, db: Optional[Session] = None) -> None:
        """Clears stored alerts (intended for automated tests)."""
        if db is not None:
            try:
                db.execute(delete(SosContactStatusRecord))
                db.execute(delete(SosAlertModel))
                db.commit()
            except Exception:
                db.rollback()
                raise
            return
        cls._alerts.clear()
        cls._alert_owners.clear()

    @staticmethod
    def is_sms_gateway_configured() -> bool:
        """Honest check for whether a real external SMS gateway is enabled in environment."""
        return os.getenv("SAFEROUTE_SMS_GATEWAY_ENABLED", "false").lower() == "true"

    @staticmethod
    def build_google_maps_link(location: Optional[SosLocationSchema]) -> Optional[str]:
        """Builds a standard Google Maps location URL from GPS coordinates."""
        if location is None:
            return None
        return f"https://maps.google.com/?q={location.latitude:.6f},{location.longitude:.6f}"

    @classmethod
    def build_prepared_message(
        cls,
        user_name: str,
        location: Optional[SosLocationSchema],
        include_location: bool,
        custom_note: Optional[str] = None,
    ) -> tuple[str, Optional[str]]:
        """Constructs the SOS emergency message text and optional Google Maps URL."""
        maps_link = cls.build_google_maps_link(location) if include_location else None

        parts = [f"EMERGENCY SOS from {user_name}: I need urgent help!"]
        if include_location and location is not None and maps_link is not None:
            parts.append(
                f"My current GPS location: {location.latitude:.6f}, {location.longitude:.6f}"
            )
            parts.append(f"Google Maps: {maps_link}")
        elif not include_location:
            parts.append("Location sharing was withheld by sender preference.")
        else:
            parts.append("Live GPS coordinates were unavailable when preparing this alert.")

        if custom_note and custom_note.strip():
            parts.append(f"Note: {custom_note.strip()}")

        parts.append("Please contact me immediately.")
        return " ".join(parts), maps_link

    @staticmethod
    def _model_to_response(row: SosAlertModel) -> SosAlertResponse:
        contact_statuses = [
            SosContactStatus(
                contact_id=c.contact_id,
                contact_name=c.contact_name,
                phone=c.phone,
                status=c.status,  # type: ignore[arg-type]
                channel=c.channel,
                detail=c.detail,
            )
            for c in row.contact_statuses
        ]
        return SosAlertResponse(
            alert_id=row.alert_id,
            status=row.status,  # type: ignore[arg-type]
            status_label=row.status_label,
            is_demo_mode=bool(row.is_demo_mode),
            emergency_services_notified=bool(row.emergency_services_notified),
            google_maps_link=row.google_maps_link,
            prepared_message=row.prepared_message,
            contact_statuses=contact_statuses,
            honest_notice=row.honest_notice,
            created_at=_ensure_utc(row.created_at).isoformat(),
            updated_at=_ensure_utc(row.updated_at).isoformat(),
        )

    @classmethod
    def trigger_alert(
        cls,
        request: SosTriggerRequest,
        db: Optional[Session] = None,
        user_id: Optional[str] = None,
    ) -> SosAlertResponse:
        """Validates explicit consent, prepares message/link, and records honest delivery state."""
        if not request.explicit_consent_confirmed:
            raise ValueError(
                "Explicit user consent is required before sharing location or preparing an SOS alert."
            )
        if not request.contacts:
            raise ValueError("At least one trusted emergency contact must be selected.")

        now_dt = datetime.now(timezone.utc)
        now_iso = now_dt.isoformat()
        alert_id = f"sos-{uuid.uuid4().hex[:10]}"

        prepared_message, maps_link = cls.build_prepared_message(
            user_name=request.user_name,
            location=request.location,
            include_location=request.include_location,
            custom_note=request.custom_note,
        )

        # Honest check: no real external SMS carrier integration is active by default
        gateway_enabled = cls.is_sms_gateway_configured()
        status_val = "pending" if gateway_enabled else "demo_only"
        status_label = (
            "Pending Gateway Delivery"
            if gateway_enabled
            else "Demo Only (Prepared — Use Device SMS/Share)"
        )
        channel_val = "backend_sms_gateway" if gateway_enabled else "backend_demo_log"
        detail_val = (
            "Queued for external SMS gateway."
            if gateway_enabled
            else "Demo only: backend does not send carrier SMS automatically. Open Device SMS or Share to send."
        )

        if db is None:
            contact_statuses = [
                SosContactStatus(
                    contact_id=c.id,
                    contact_name=c.name,
                    phone=c.phone,
                    status=status_val,
                    channel=channel_val,
                    detail=detail_val,
                )
                for c in request.contacts
            ]
            alert = SosAlertResponse(
                alert_id=alert_id,
                status=status_val,
                status_label=status_label,
                is_demo_mode=not gateway_enabled,
                emergency_services_notified=False,
                google_maps_link=maps_link,
                prepared_message=prepared_message,
                contact_statuses=contact_statuses,
                honest_notice=HONEST_DEMO_NOTICE,
                created_at=now_iso,
                updated_at=now_iso,
            )
            cls._alerts[alert_id] = alert
            cls._alert_owners[alert_id] = user_id
            return alert

        clean_note = request.custom_note.strip() if request.custom_note else None
        if clean_note == "":
            clean_note = None

        loc = request.location if request.include_location else None
        alert_row = SosAlertModel(
            alert_id=alert_id,
            user_id=user_id,
            user_name=request.user_name,
            status=status_val,
            status_label=status_label,
            is_demo_mode=not gateway_enabled,
            emergency_services_notified=False,
            include_location=request.include_location,
            latitude=loc.latitude if loc is not None else None,
            longitude=loc.longitude if loc is not None else None,
            accuracy_meters=loc.accuracy_meters if loc is not None else None,
            location=_point_ewkt(loc),
            google_maps_link=maps_link,
            prepared_message=prepared_message,
            custom_note=clean_note,
            explicit_consent_confirmed=True,
            honest_notice=HONEST_DEMO_NOTICE,
            created_at=now_dt,
            updated_at=now_dt,
            contact_statuses=[
                SosContactStatusRecord(
                    contact_id=c.id,
                    contact_name=c.name,
                    phone=c.phone,
                    status=status_val,
                    channel=channel_val,
                    detail=detail_val,
                    updated_at=now_dt,
                )
                for c in request.contacts
            ],
        )
        try:
            db.add(alert_row)
            if inspect(db.get_bind()).has_table(EmergencyEventRecord.__tablename__):
                db.add(
                    EmergencyEventRecord(
                        id=f"evt_{uuid.uuid4().hex[:12]}",
                        alert_id=alert_id,
                        event_type="triggered",
                        detail=f"Prepared alert for {len(request.contacts)} contact(s).",
                        location_shared=loc is not None,
                        created_at=now_dt,
                    )
                )
            db.commit()
            db.refresh(alert_row)
        except Exception:
            db.rollback()
            raise

        return cls._model_to_response(alert_row)

    @classmethod
    def cancel_alert(
        cls,
        alert_id: str,
        reason: Optional[str] = None,
        db: Optional[Session] = None,
    ) -> SosAlertResponse:
        """Cancels an active or demo SOS alert."""
        return cls._transition_status(
            alert_id=alert_id,
            new_status="cancelled",
            status_label="Cancelled by User",
            detail=reason or "Cancelled before further sharing.",
            notice="SOS alert cancelled. No further automated alerts or background location updates are active.",
            db=db,
        )

    @classmethod
    def stop_alert(
        cls,
        alert_id: str,
        reason: Optional[str] = None,
        db: Optional[Session] = None,
    ) -> SosAlertResponse:
        """Stops an active SOS alert."""
        return cls._transition_status(
            alert_id=alert_id,
            new_status="stopped",
            status_label="Stopped by User",
            detail=reason or "Alert stopped by user.",
            notice="SOS alert stopped. Location sharing and alert activity have ended.",
            db=db,
        )

    @classmethod
    def record_device_handoff(
        cls,
        alert_id: str,
        channel: str = "device_sms",
        db: Optional[Session] = None,
    ) -> SosAlertResponse:
        """Records user-confirmed handoff to the device's native messaging/share app."""
        return cls._transition_status(
            alert_id=alert_id,
            new_status="sent",
            status_label=f"Handed Off via {channel}",
            detail=f"User confirmed opening {channel} to send alert.",
            notice=(
                f"Prepared alert handed off to {channel}. Confirm tapping Send inside your device app. "
                "Police/112 emergency services are NOT notified automatically."
            ),
            channel_override=channel,
            db=db,
        )

    @classmethod
    def get_alert(
        cls,
        alert_id: str,
        db: Optional[Session] = None,
    ) -> Optional[SosAlertResponse]:
        if db is None:
            return cls._alerts.get(alert_id)

        stmt = (
            select(SosAlertModel)
            .options(selectinload(SosAlertModel.contact_statuses))
            .where(SosAlertModel.alert_id == alert_id)
        )
        row = db.scalar(stmt)
        if row is None:
            return None
        return cls._model_to_response(row)

    @classmethod
    def get_alert_owner_id(
        cls,
        alert_id: str,
        db: Optional[Session] = None,
    ) -> Optional[str]:
        if db is None:
            return cls._alert_owners.get(alert_id)
        stmt = select(SosAlertModel.user_id).where(SosAlertModel.alert_id == alert_id)
        return db.scalar(stmt)

    @classmethod
    def list_recent_events(
        cls,
        alert_id: Optional[str] = None,
        limit: int = 25,
        db: Optional[Session] = None,
    ) -> list[dict]:
        """Returns recent SOS audit events from DB (or empty list in memory-only mode)."""
        if db is None:
            alerts = list(cls._alerts.values())
            if alert_id:
                alerts = [a for a in alerts if a.alert_id == alert_id]
            return [
                {
                    "id": f"mem_{a.alert_id}",
                    "alert_id": a.alert_id,
                    "event_type": a.status,
                    "detail": a.status_label,
                    "location_shared": bool(a.include_location and a.google_maps_link),
                    "created_at": a.updated_at,
                }
                for a in reversed(alerts[-limit:])
            ]

        stmt = select(EmergencyEventRecord).order_by(EmergencyEventRecord.created_at.desc()).limit(limit)
        if alert_id:
            stmt = stmt.where(EmergencyEventRecord.alert_id == alert_id)
        rows = db.scalars(stmt).all()
        return [
            {
                "id": r.id,
                "alert_id": r.alert_id,
                "event_type": r.event_type,
                "detail": r.detail,
                "location_shared": r.location_shared,
                "created_at": r.created_at.isoformat(),
            }
            for r in rows
        ]

    @classmethod
    def get_gateway_status(cls) -> SosGatewayStatusResponse:
        gateway_enabled = cls.is_sms_gateway_configured()
        return SosGatewayStatusResponse(
            status="operational",
            sms_gateway_configured=gateway_enabled,
            emergency_dispatch_integrated=False,
            mode="live_gateway" if gateway_enabled else "demo_only_with_device_handoff",
            notice=NO_AUTO_POLICE_NOTICE,
        )

    @classmethod
    def _transition_status(
        cls,
        alert_id: str,
        new_status: str,
        status_label: str,
        detail: str,
        notice: str,
        channel_override: Optional[str] = None,
        db: Optional[Session] = None,
    ) -> SosAlertResponse:
        if db is None:
            existing = cls._alerts.get(alert_id)
            if existing is None:
                raise KeyError(f"SOS alert '{alert_id}' not found.")

            now_iso = datetime.now(timezone.utc).isoformat()
            updated_contacts = [
                SosContactStatus(
                    contact_id=c.contact_id,
                    contact_name=c.contact_name,
                    phone=c.phone,
                    status=new_status,  # type: ignore[arg-type]
                    channel=channel_override or c.channel,
                    detail=detail,
                )
                for c in existing.contact_statuses
            ]

            updated = existing.model_copy(
                update={
                    "status": new_status,
                    "status_label": status_label,
                    "contact_statuses": updated_contacts,
                    "honest_notice": notice,
                    "updated_at": now_iso,
                }
            )
            cls._alerts[alert_id] = updated
            return updated

        stmt = (
            select(SosAlertModel)
            .options(selectinload(SosAlertModel.contact_statuses))
            .where(SosAlertModel.alert_id == alert_id)
        )
        row = db.scalar(stmt)
        if row is None:
            raise KeyError(f"SOS alert '{alert_id}' not found.")

        now_dt = datetime.now(timezone.utc)
        try:
            row.status = new_status
            row.status_label = status_label
            row.honest_notice = notice
            row.emergency_services_notified = False
            row.updated_at = now_dt
            for c in row.contact_statuses:
                c.status = new_status
                if channel_override:
                    c.channel = channel_override
                c.detail = detail
                c.updated_at = now_dt
            if inspect(db.get_bind()).has_table(EmergencyEventRecord.__tablename__):
                db.add(
                    EmergencyEventRecord(
                        id=f"evt_{uuid.uuid4().hex[:12]}",
                        alert_id=alert_id,
                        user_id=row.user_id,
                        event_type=new_status,
                        detail=detail[:500],
                        location_shared=bool(row.include_location and row.latitude is not None),
                        created_at=now_dt,
                    )
                )
            db.commit()
            db.refresh(row)
        except Exception:
            db.rollback()
            raise

        return cls._model_to_response(row)
