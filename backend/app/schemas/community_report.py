"""
Pydantic schemas for Stage 9 – Community Safety Reports.
Enforces category validation, status controls, expiration/stale metadata,
and strict privacy (no reporter personal details exposed).
"""
from datetime import datetime
from typing import List, Literal, Optional
from pydantic import BaseModel, Field

ReportCategoryLiteral = Literal[
    "Broken Streetlight",
    "Dark Road",
    "Harassment Concern",
    "Suspicious Activity",
    "Road Obstruction",
    "Other",
]

ReportStatusLiteral = Literal["Pending", "Reviewed", "Resolved"]


class CommunityReportCreateRequest(BaseModel):
    category: ReportCategoryLiteral = Field(..., description="Predefined hazard/safety report category")
    description: Optional[str] = Field(None, max_length=400, description="Optional non-personal context")
    latitude: float = Field(..., ge=-90.0, le=90.0, description="Report latitude in decimal degrees")
    longitude: float = Field(..., ge=-180.0, le=180.0, description="Report longitude in decimal degrees")
    reported_at: Optional[datetime] = Field(
        None,
        description="Optional report timestamp (UTC ISO 8601); defaults to server UTC now",
    )


class CommunityReportResponse(BaseModel):
    id: str
    category: ReportCategoryLiteral
    description: Optional[str] = None
    latitude: float
    longitude: float
    distance_meters: Optional[float] = None
    reported_at: str
    expires_at: str
    is_stale: bool
    is_expired: bool
    status: ReportStatusLiteral
    is_community_submitted: bool = True
    is_verified: bool = Field(
        False,
        description="Community reports are NOT automatically verified by authorities.",
    )
    is_demo_data: bool = Field(
        False,
        description="True when entry is seeded demo/sample data rather than live user submission.",
    )
    verification_notice: str
    stale_warning: Optional[str] = None


class NearbyReportsResponse(BaseModel):
    reports: List[CommunityReportResponse]
    total_count: int
    radius_meters: float
    has_demo_data: bool
    disclaimer: str


class ReportStatusUpdateRequest(BaseModel):
    status: ReportStatusLiteral
    moderation_note: Optional[str] = Field(None, max_length=250)
