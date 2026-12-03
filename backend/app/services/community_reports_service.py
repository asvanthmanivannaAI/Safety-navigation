"""
Community Safety Reports Service (Stage 9).
Supports submission, nearby spatial lookup, duplicate prevention, stale/expiration
tracking, and moderator-authorized status updates while strictly omitting PII.
"""
from datetime import datetime, timedelta, timezone
import hmac
import math
from typing import Dict, List, Optional
import uuid

from app.core.config import settings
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


class CommunityReportsService:
    """In-memory repository and validation logic for Stage 9 community safety reports."""

    _reports: Dict[str, dict] = {}
    _seeded: bool = False

    @classmethod
    def _ensure_seeded(cls) -> None:
        if not cls._seeded:
            cls.reset_to_defaults()

    @classmethod
    def reset_to_defaults(cls, include_demo_samples: bool = True) -> None:
        """Resets report storage; optionally seeds clearly labeled demo sample reports."""
        cls._reports.clear()
        cls._seeded = True
        if not include_demo_samples:
            return

        now = datetime.now(timezone.utc)
        demo_entries = [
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
        for entry in demo_entries:
            cls._reports[entry["id"]] = entry

    @classmethod
    def _to_response(
        cls,
        raw: dict,
        now: datetime,
        distance_meters: Optional[float] = None,
    ) -> CommunityReportResponse:
        reported_at: datetime = raw["reported_at"]
        expires_at: datetime = raw["expires_at"]
        is_stale = (now - reported_at) > STALE_AFTER
        is_expired = now >= expires_at
        is_demo = bool(raw.get("is_demo_data", False))

        notice = (
            "Demo Sample (Unverified — For Demonstration Only)"
            if is_demo
            else VERIFICATION_NOTICE
        )

        return CommunityReportResponse(
            id=raw["id"],
            category=raw["category"],
            description=raw.get("description"),
            latitude=raw["latitude"],
            longitude=raw["longitude"],
            distance_meters=round(distance_meters, 1) if distance_meters is not None else None,
            reported_at=reported_at.isoformat(),
            expires_at=expires_at.isoformat(),
            is_stale=is_stale,
            is_expired=is_expired,
            status=raw["status"],
            is_community_submitted=True,
            is_verified=False,
            is_demo_data=is_demo,
            verification_notice=notice,
            stale_warning=STALE_WARNING_TEXT if is_stale else None,
        )

    @classmethod
    def submit_report(cls, request: CommunityReportCreateRequest) -> CommunityReportResponse:
        """Validates, prevents recent nearby duplicates, and records an anonymous report."""
        cls._ensure_seeded()
        now = datetime.now(timezone.utc)
        reported_at = request.reported_at or now
        if reported_at.tzinfo is None:
            reported_at = reported_at.replace(tzinfo=timezone.utc)

        # Prevent duplicate reports of same category within 50m & 30 minutes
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

        clean_desc = request.description.strip() if request.description else None
        if clean_desc == "":
            clean_desc = None

        report_id = f"rep-{uuid.uuid4().hex[:10]}"
        raw = {
            "id": report_id,
            "category": request.category,
            "description": clean_desc,
            "latitude": request.latitude,
            "longitude": request.longitude,
            "reported_at": reported_at,
            "expires_at": reported_at + DEFAULT_EXPIRY,
            "status": "Pending",
            "is_demo_data": False,
        }
        cls._reports[report_id] = raw
        return cls._to_response(raw, now=now, distance_meters=0.0)

    @classmethod
    def get_nearby_reports(
        cls,
        latitude: float,
        longitude: float,
        radius_meters: float = 5000.0,
        category: Optional[ReportCategoryLiteral] = None,
        include_expired: bool = False,
        include_demo: bool = True,
    ) -> NearbyReportsResponse:
        """Returns nearby community safety reports sorted by distance and recency."""
        cls._ensure_seeded()
        now = datetime.now(timezone.utc)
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
                resp = cls._to_response(raw, now=now, distance_meters=dist)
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

    @classmethod
    def update_report_status(
        cls,
        report_id: str,
        new_status: ReportStatusLiteral,
        moderator_token: Optional[str],
    ) -> CommunityReportResponse:
        """Updates report moderation status only when valid moderator authorization is supplied."""
        cls._ensure_seeded()
        expected = settings.MODERATOR_KEY
        if not moderator_token or not hmac.compare_digest(moderator_token.strip(), expected):
            raise PermissionError("Moderator authorization is required to update report status.")

        raw = cls._reports.get(report_id)
        if raw is None:
            raise KeyError(f"Community report '{report_id}' not found.")

        raw["status"] = new_status
        return cls._to_response(raw, now=datetime.now(timezone.utc))
