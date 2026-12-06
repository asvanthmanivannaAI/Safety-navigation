"""
Community Safety Reports Service (Stage 9 / Phase 3 Stage 1 Step 3).
Supports PostgreSQL + PostGIS (Geography ST_DWithin/ST_Distance) via SQLAlchemy 2.x,
with SQLite dialect compatibility for automated tests and optional in-memory fallback
when DATABASE_URL is not configured. Strictly omits reporter PII.
"""
from datetime import datetime, timedelta, timezone
import hmac
import math
from typing import Dict, List, Optional, Tuple
import uuid

from sqlalchemy import Select, and_, delete, desc, func, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import verify_secret_token
from app.services.admin_audit_service import AdminAuditService
from app.models.community_report import CommunityReport as CommunityReportModel
from app.schemas.community_report import (
    CommunityReportCreateRequest,
    CommunityReportResponse,
    NearbyReportsResponse,
    ReportCategoryLiteral,
    ReportStatusLiteral,
)

COMMUNITY_DISCLAIMER = (
    "Community reports are user-submitted and NOT automatically verified by SafeRoute or police. "
    "Conditions may change quickly; always remain alert."
)
VERIFICATION_NOTICE = "Community-submitted (Unverified)"
STALE_WARNING_TEXT = "Older report (>48h) — conditions may have changed."

STALE_AFTER = timedelta(hours=48)
DEFAULT_EXPIRY = timedelta(days=7)
DUPLICATE_WINDOW = timedelta(minutes=30)
DUPLICATE_RADIUS_METERS = 50.0
DEMO_REPORT_IDS = ("demo-rep-1", "demo-rep-2")


class DuplicateReportError(Exception):
    """Raised when a matching report was submitted very recently nearby."""


def haversine_meters(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Calculates great-circle distance in meters between two WGS84 coordinates."""
    r = 6371000.0
    phi1 = math.radians(lat1)
    phi2 = math.radians(lat2)
    d_phi = math.radians(lat2 - lat1)
    d_lambda = math.radians(lon2 - lon1)
    a = (
        math.sin(d_phi / 2.0) ** 2
        + math.cos(phi1) * math.cos(phi2) * (math.sin(d_lambda / 2.0) ** 2)
    )
    c = 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))
    return r * c


def _ensure_utc(dt: datetime) -> datetime:
    """Normalizes naive datetimes (e.g. from SQLite) to UTC-aware datetimes."""
    if dt.tzinfo is None:
        return dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def _point_ewkt(latitude: float, longitude: float) -> str:
    """Formats WGS84 point as PostGIS EWKT (longitude first)."""
    return f"SRID=4326;POINT({longitude} {latitude})"


def _default_demo_entries(now: datetime) -> List[dict]:
    return [
        {
            "id": "demo-rep-1",
            "category": "Broken Streetlight",
            "description": "Sample demo report: Corner lamp flickering near pedestrian crossing.",
            "latitude": 12.9722,
            "longitude": 77.5955,
            "reported_at": now - timedelta(hours=4),
            "expires_at": (now - timedelta(hours=4)) + DEFAULT_EXPIRY,
            "status": "Pending",
            "is_demo_data": True,
        },
        {
            "id": "demo-rep-2",
            "category": "Dark Road",
            "description": "Sample demo report: Unlit side lane segment after sunset.",
            "latitude": 12.9708,
            "longitude": 77.5938,
            "reported_at": now - timedelta(hours=60),
            "expires_at": (now - timedelta(hours=60)) + DEFAULT_EXPIRY,
            "status": "Reviewed",
            "is_demo_data": True,
        },
    ]


class CommunityReportsService:
    """Repository and validation logic for Stage 9 community safety reports."""

    _reports: Dict[str, dict] = {}
    _seeded: bool = False

    @classmethod
    def _ensure_seeded(cls) -> None:
        if not cls._seeded:
            cls.reset_to_defaults(include_demo_samples=settings.SEED_DEMO_REPORTS)

    @staticmethod
    def _is_postgresql(db: Session) -> bool:
        bind = db.get_bind()
        return bind is not None and bind.dialect.name == "postgresql"

    @classmethod
    def seed_demo_reports_if_empty(
        cls,
        db: Session,
        *,
        include_demo_samples: bool = True,
    ) -> int:
        """
        Seeds the two Bengaluru demo reports only when the table is empty
        and seeding is enabled, preventing duplicates across restarts.
        """
        if not include_demo_samples or not settings.SEED_DEMO_REPORTS:
            return 0

        existing_count = db.scalar(
            select(func.count()).select_from(CommunityReportModel)
        )
        if existing_count and existing_count > 0:
            return 0

        now = datetime.now(timezone.utc)
        inserted = 0
        try:
            for entry in _default_demo_entries(now):
                db.add(
                    CommunityReportModel(
                        id=entry["id"],
                        category=entry["category"],
                        description=entry["description"],
                        latitude=entry["latitude"],
                        longitude=entry["longitude"],
                        location=_point_ewkt(entry["latitude"], entry["longitude"]),
                        reported_at=entry["reported_at"],
                        expires_at=entry["expires_at"],
                        status=entry["status"],
                        is_demo_data=True,
                    )
                )
                inserted += 1
            db.commit()
        except Exception:
            db.rollback()
            raise
        return inserted

    @classmethod
    def reset_to_defaults(
        cls,
        include_demo_samples: bool = True,
        db: Optional[Session] = None,
    ) -> None:
        """Resets report storage; optionally seeds clearly labeled demo sample reports."""
        if db is not None:
            try:
                db.execute(delete(CommunityReportModel))
                db.commit()
            except Exception:
                db.rollback()
                raise
            if include_demo_samples:
                cls.seed_demo_reports_if_empty(db, include_demo_samples=True)
            return

        cls._reports.clear()
        cls._seeded = True
        if not include_demo_samples:
            return

        now = datetime.now(timezone.utc)
        for entry in _default_demo_entries(now):
            cls._reports[entry["id"]] = entry

    @classmethod
    def _to_response(
        cls,
        *,
        report_id: str,
        category: str,
        description: Optional[str],
        latitude: float,
        longitude: float,
        reported_at: datetime,
        expires_at: datetime,
        status: str,
        is_demo_data: bool,
        now: datetime,
        distance_meters: Optional[float] = None,
    ) -> CommunityReportResponse:
        reported_utc = _ensure_utc(reported_at)
        expires_utc = _ensure_utc(expires_at)
        is_stale = (now - reported_utc) > STALE_AFTER
        is_expired = now >= expires_utc

        notice = (
            "Demo Sample (Unverified — For Demonstration Only)"
            if is_demo_data
            else VERIFICATION_NOTICE
        )

        return CommunityReportResponse(
            id=report_id,
            category=category,  # type: ignore[arg-type]
            description=description,
            latitude=latitude,
            longitude=longitude,
            distance_meters=round(distance_meters, 1) if distance_meters is not None else None,
            reported_at=reported_utc.isoformat(),
            expires_at=expires_utc.isoformat(),
            is_stale=is_stale,
            is_expired=is_expired,
            status=status,  # type: ignore[arg-type]
            is_community_submitted=True,
            is_verified=False,
            is_demo_data=is_demo_data,
            verification_notice=notice,
            stale_warning=STALE_WARNING_TEXT if is_stale else None,
        )

    @classmethod
    def _model_to_response(
        cls,
        row: CommunityReportModel,
        now: datetime,
        distance_meters: Optional[float] = None,
    ) -> CommunityReportResponse:
        return cls._to_response(
            report_id=row.id,
            category=row.category,
            description=row.description,
            latitude=row.latitude,
            longitude=row.longitude,
            reported_at=row.reported_at,
            expires_at=row.expires_at,
            status=row.status,
            is_demo_data=bool(row.is_demo_data),
            now=now,
            distance_meters=distance_meters,
        )

    @staticmethod
    def build_postgis_duplicate_stmt(
        *,
        category: str,
        latitude: float,
        longitude: float,
        reported_at: datetime,
        now: datetime,
    ) -> Select[Tuple[CommunityReportModel, float]]:
        """Builds a PostGIS Geography ST_DWithin query for 50m / 30min duplicate detection."""
        target_geog = func.ST_GeogFromText(_point_ewkt(latitude, longitude))
        window_start = reported_at - DUPLICATE_WINDOW
        window_end = reported_at + DUPLICATE_WINDOW
        dist_expr = func.ST_Distance(CommunityReportModel.location, target_geog).label(
            "distance_meters"
        )
        return (
            select(CommunityReportModel, dist_expr)
            .where(
                and_(
                    CommunityReportModel.category == category,
                    CommunityReportModel.expires_at > now,
                    CommunityReportModel.reported_at >= window_start,
                    CommunityReportModel.reported_at <= window_end,
                    func.ST_DWithin(
                        CommunityReportModel.location,
                        target_geog,
                        DUPLICATE_RADIUS_METERS,
                    ),
                )
            )
            .order_by(dist_expr)
            .limit(1)
        )

    @staticmethod
    def build_postgis_nearby_stmt(
        *,
        latitude: float,
        longitude: float,
        radius_meters: float,
        category: Optional[str],
        include_expired: bool,
        include_demo: bool,
        now: datetime,
    ) -> Select[Tuple[CommunityReportModel, float]]:
        """Builds a PostGIS Geography ST_DWithin + ST_Distance query sorted by distance and recency."""
        target_geog = func.ST_GeogFromText(_point_ewkt(latitude, longitude))
        dist_expr = func.ST_Distance(CommunityReportModel.location, target_geog).label(
            "distance_meters"
        )
        filters = [
            func.ST_DWithin(CommunityReportModel.location, target_geog, radius_meters)
        ]
        if not include_demo:
            filters.append(CommunityReportModel.is_demo_data.is_(False))
        if category is not None:
            filters.append(CommunityReportModel.category == category)
        if not include_expired:
            filters.append(CommunityReportModel.expires_at > now)

        return (
            select(CommunityReportModel, dist_expr)
            .where(and_(*filters))
            .order_by(dist_expr, desc(CommunityReportModel.reported_at))
        )

    @classmethod
    def submit_report(
        cls,
        request: CommunityReportCreateRequest,
        db: Optional[Session] = None,
    ) -> CommunityReportResponse:
        """Validates, prevents recent nearby duplicates, and records an anonymous report."""
        now = datetime.now(timezone.utc)
        reported_at = _ensure_utc(request.reported_at or now)
        expires_at = reported_at + DEFAULT_EXPIRY
        clean_desc = request.description.strip() if request.description else None
        if clean_desc == "":
            clean_desc = None

        if db is None:
            cls._ensure_seeded()
            for existing in cls._reports.values():
                if existing["category"] != request.category:
                    continue
                if now >= existing["expires_at"]:
                    continue
                age = abs((reported_at - existing["reported_at"]).total_seconds())
                if age <= DUPLICATE_WINDOW.total_seconds():
                    dist = haversine_meters(
                        request.latitude,
                        request.longitude,
                        existing["latitude"],
                        existing["longitude"],
                    )
                    if dist <= DUPLICATE_RADIUS_METERS:
                        raise DuplicateReportError(
                            f"A '{request.category}' report was already submitted nearby ({round(dist)}m away) within the last 30 minutes."
                        )

            report_id = f"rep-{uuid.uuid4().hex[:10]}"
            raw = {
                "id": report_id,
                "category": request.category,
                "description": clean_desc,
                "latitude": request.latitude,
                "longitude": request.longitude,
                "reported_at": reported_at,
                "expires_at": expires_at,
                "status": "Pending",
                "is_demo_data": False,
            }
            cls._reports[report_id] = raw
            return cls._to_response(
                report_id=report_id,
                category=request.category,
                description=clean_desc,
                latitude=request.latitude,
                longitude=request.longitude,
                reported_at=reported_at,
                expires_at=expires_at,
                status="Pending",
                is_demo_data=False,
                now=now,
                distance_meters=0.0,
            )

        cls.seed_demo_reports_if_empty(db)

        if cls._is_postgresql(db):
            dup_stmt = cls.build_postgis_duplicate_stmt(
                category=request.category,
                latitude=request.latitude,
                longitude=request.longitude,
                reported_at=reported_at,
                now=now,
            )
            dup_row = db.execute(dup_stmt).first()
            if dup_row is not None:
                dist = float(dup_row[1])
                raise DuplicateReportError(
                    f"A '{request.category}' report was already submitted nearby ({round(dist)}m away) within the last 30 minutes."
                )
        else:
            window_start = reported_at - DUPLICATE_WINDOW
            window_end = reported_at + DUPLICATE_WINDOW
            candidates = db.scalars(
                select(CommunityReportModel).where(
                    and_(
                        CommunityReportModel.category == request.category,
                        CommunityReportModel.expires_at > now,
                        CommunityReportModel.reported_at >= window_start,
                        CommunityReportModel.reported_at <= window_end,
                    )
                )
            ).all()
            for existing in candidates:
                dist = haversine_meters(
                    request.latitude,
                    request.longitude,
                    existing.latitude,
                    existing.longitude,
                )
                if dist <= DUPLICATE_RADIUS_METERS:
                    raise DuplicateReportError(
                        f"A '{request.category}' report was already submitted nearby ({round(dist)}m away) within the last 30 minutes."
                    )

        report_id = f"rep-{uuid.uuid4().hex[:10]}"
        record = CommunityReportModel(
            id=report_id,
            category=request.category,
            description=clean_desc,
            latitude=request.latitude,
            longitude=request.longitude,
            location=_point_ewkt(request.latitude, request.longitude),
            reported_at=reported_at,
            expires_at=expires_at,
            status="Pending",
            is_demo_data=False,
        )
        try:
            db.add(record)
            db.commit()
            db.refresh(record)
        except Exception:
            db.rollback()
            raise

        return cls._model_to_response(record, now=now, distance_meters=0.0)

    @classmethod
    def get_nearby_reports(
        cls,
        latitude: float,
        longitude: float,
        radius_meters: float = 5000.0,
        category: Optional[ReportCategoryLiteral] = None,
        include_expired: bool = False,
        include_demo: bool = True,
        db: Optional[Session] = None,
    ) -> NearbyReportsResponse:
        """Returns nearby community safety reports sorted by distance and recency."""
        now = datetime.now(timezone.utc)

        if db is None:
            cls._ensure_seeded()
            matched: List[tuple[float, datetime, CommunityReportResponse]] = []

            for raw in cls._reports.values():
                if not include_demo and raw.get("is_demo_data", False):
                    continue
                if category is not None and raw["category"] != category:
                    continue
                if not include_expired and now >= raw["expires_at"]:
                    continue

                dist = haversine_meters(latitude, longitude, raw["latitude"], raw["longitude"])
                if dist <= radius_meters:
                    resp = cls._to_response(
                        report_id=raw["id"],
                        category=raw["category"],
                        description=raw.get("description"),
                        latitude=raw["latitude"],
                        longitude=raw["longitude"],
                        reported_at=raw["reported_at"],
                        expires_at=raw["expires_at"],
                        status=raw["status"],
                        is_demo_data=bool(raw.get("is_demo_data", False)),
                        now=now,
                        distance_meters=dist,
                    )
                    matched.append((dist, raw["reported_at"], resp))

            matched.sort(key=lambda item: (item[0], -item[1].timestamp()))
            items = [item[2] for item in matched]

            return NearbyReportsResponse(
                reports=items,
                total_count=len(items),
                radius_meters=radius_meters,
                has_demo_data=any(r.is_demo_data for r in items),
                disclaimer=COMMUNITY_DISCLAIMER,
            )

        cls.seed_demo_reports_if_empty(db)

        if cls._is_postgresql(db):
            stmt = cls.build_postgis_nearby_stmt(
                latitude=latitude,
                longitude=longitude,
                radius_meters=radius_meters,
                category=category,
                include_expired=include_expired,
                include_demo=include_demo,
                now=now,
            )
            rows = db.execute(stmt).all()
            items = [
                cls._model_to_response(row[0], now=now, distance_meters=float(row[1]))
                for row in rows
            ]
        else:
            filters = []
            if not include_demo:
                filters.append(CommunityReportModel.is_demo_data.is_(False))
            if category is not None:
                filters.append(CommunityReportModel.category == category)
            if not include_expired:
                filters.append(CommunityReportModel.expires_at > now)

            stmt_sqlite = select(CommunityReportModel)
            if filters:
                stmt_sqlite = stmt_sqlite.where(and_(*filters))

            rows_sqlite = db.scalars(stmt_sqlite).all()
            matched_db: List[tuple[float, datetime, CommunityReportResponse]] = []
            for row in rows_sqlite:
                dist = haversine_meters(latitude, longitude, row.latitude, row.longitude)
                if dist <= radius_meters:
                    resp = cls._model_to_response(row, now=now, distance_meters=dist)
                    matched_db.append((dist, _ensure_utc(row.reported_at), resp))

            matched_db.sort(key=lambda item: (item[0], -item[1].timestamp()))
            items = [item[2] for item in matched_db]

        return NearbyReportsResponse(
            reports=items,
            total_count=len(items),
            radius_meters=radius_meters,
            has_demo_data=any(r.is_demo_data for r in items),
            disclaimer=COMMUNITY_DISCLAIMER,
        )

    @classmethod
    def update_report_status(
        cls,
        report_id: str,
        new_status: ReportStatusLiteral,
        moderator_token: Optional[str],
        moderation_note: Optional[str] = None,
        db: Optional[Session] = None,
    ) -> CommunityReportResponse:
        """Updates report moderation status only when valid moderator authorization is supplied."""
        if not verify_secret_token(
            moderator_token,
            settings.MODERATOR_KEY,
            reject_weak=settings.is_production(),
        ):
            AdminAuditService.record_event(
                category="moderator_action",
                action="moderate_report_denied",
                outcome="denied",
                actor_type="anonymous",
                target_type="community_report",
                target_id=report_id,
                summary="Rejected report moderation attempt (invalid moderator token).",
                db=db,
            )
            raise PermissionError("Moderator authorization is required to update report status.")

        AdminAuditService.record_event(
            category="moderator_action",
            action="moderate_report",
            outcome="success",
            actor_type="moderator",
            actor_id="moderator:verified",
            target_type="community_report",
            target_id=report_id,
            summary=f"Moderated community report status to {new_status}.",
            db=db,
        )

        clean_note = moderation_note.strip() if moderation_note else None
        if clean_note == "":
            clean_note = None
        now = datetime.now(timezone.utc)

        if db is None:
            cls._ensure_seeded()
            raw = cls._reports.get(report_id)
            if raw is None:
                raise KeyError(f"Community report '{report_id}' not found.")

            raw["status"] = new_status
            if clean_note is not None:
                raw["moderation_note"] = clean_note
            raw["moderated_at"] = now
            return cls._to_response(
                report_id=raw["id"],
                category=raw["category"],
                description=raw.get("description"),
                latitude=raw["latitude"],
                longitude=raw["longitude"],
                reported_at=raw["reported_at"],
                expires_at=raw["expires_at"],
                status=raw["status"],
                is_demo_data=bool(raw.get("is_demo_data", False)),
                now=now,
            )

        cls.seed_demo_reports_if_empty(db)
        record = db.get(CommunityReportModel, report_id)
        if record is None:
            raise KeyError(f"Community report '{report_id}' not found.")

        try:
            record.status = new_status
            if clean_note is not None:
                record.moderation_note = clean_note
            record.moderated_at = now
            db.commit()
            db.refresh(record)
        except Exception:
            db.rollback()
            raise

        return cls._model_to_response(record, now=now)
