"""
Emergency SOS Management Service (Stage 8).
Handles consent-verified SOS alert preparation, Google Maps link formatting,
honest delivery status reporting (demo_only / pending / sent / failed),
and clean cancellation/stopping without false claims of carrier/police dispatch.
"""
from datetime import datetime, timezone
import os
from typing import Dict, Optional
import uuid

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


class SosService:
    """In-memory session store and business logic for Stage 8 SOS alerts."""

    _alerts: Dict[str, SosAlertResponse] = {}

    @classmethod
    def clear_alerts(cls) -> None:
        """Clears stored alerts (intended for automated tests)."""
        cls._alerts.clear()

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

    @classmethod
    def trigger_alert(cls, request: SosTriggerRequest) -> SosAlertResponse:
        """Validates explicit consent, prepares message/link, and records honest delivery status."""
        if not request.explicit_consent_confirmed:
            raise ValueError(
                "Explicit user consent is required before sharing location or preparing an SOS alert."
            )
        if not request.contacts:
            raise ValueError("At least one trusted emergency contact must be selected.")

        now_iso = datetime.now(timezone.utc).isoformat()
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

        contact_statuses = [
            SosContactStatus(
                contact_id=c.id,
                contact_name=c.name,
                phone=c.phone,
                status=status_val,
                channel="backend_sms_gateway" if gateway_enabled else "backend_demo_log",
                detail=(
                    "Queued for external SMS gateway."
                    if gateway_enabled
                    else "Demo only: backend does not send carrier SMS automatically. Open Device SMS or Share to send."
                ),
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
        return alert

    @classmethod
    def cancel_alert(cls, alert_id: str, reason: Optional[str] = None) -> SosAlertResponse:
        """Cancels an active or demo SOS alert."""
        return cls._transition_status(
            alert_id=alert_id,
            new_status="cancelled",
            status_label="Cancelled by User",
            detail=reason or "Cancelled before further sharing.",
            notice="SOS alert cancelled. No further automated alerts or background location updates are active.",
        )

    @classmethod
    def stop_alert(cls, alert_id: str, reason: Optional[str] = None) -> SosAlertResponse:
        """Stops an active SOS alert."""
        return cls._transition_status(
            alert_id=alert_id,
            new_status="stopped",
            status_label="Stopped by User",
            detail=reason or "Alert stopped by user.",
            notice="SOS alert stopped. Location sharing and alert activity have ended.",
        )

    @classmethod
    def record_device_handoff(
        cls,
        alert_id: str,
        channel: str = "device_sms",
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
        )

    @classmethod
    def get_alert(cls, alert_id: str) -> Optional[SosAlertResponse]:
        return cls._alerts.get(alert_id)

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
    ) -> SosAlertResponse:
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
