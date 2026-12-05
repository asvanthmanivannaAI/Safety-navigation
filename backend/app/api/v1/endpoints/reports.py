"""
Community Safety Reports Endpoints (Stage 9).
"""
from typing import Optional
from fastapi import APIRouter, Depends, Header, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.db.session import get_optional_db
from app.schemas.community_report import (
    CommunityReportCreateRequest,
    CommunityReportResponse,
    NearbyReportsResponse,
    ReportCategoryLiteral,
    ReportStatusUpdateRequest,
)
from app.services.community_reports_service import (
    CommunityReportsService,
    DuplicateReportError,
)

router = APIRouter()


@router.post(
    "",
    response_model=CommunityReportResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Submit an anonymous community safety report",
)
def submit_community_report(
    request: CommunityReportCreateRequest,
    db: Optional[Session] = Depends(get_optional_db),
):
    """Records a community safety report without storing reporter PII."""
    try:
        return CommunityReportsService.submit_report(request, db=db)
    except DuplicateReportError as e:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(e),
        )


@router.get(
    "/nearby",
    response_model=NearbyReportsResponse,
    status_code=status.HTTP_200_OK,
    summary="Retrieve nearby community safety reports",
)
def get_nearby_reports(
    lat: float = Query(..., ge=-90.0, le=90.0, description="Query latitude"),
    lng: float = Query(..., ge=-180.0, le=180.0, description="Query longitude"),
    radius_meters: float = Query(5000.0, ge=100.0, le=25000.0, description="Search radius in meters"),
    category: Optional[ReportCategoryLiteral] = Query(None, description="Optional category filter"),
    include_expired: bool = Query(False, description="Include expired reports"),
    include_demo: bool = Query(True, description="Include clearly labeled demo sample reports"),
    db: Optional[Session] = Depends(get_optional_db),
):
    return CommunityReportsService.get_nearby_reports(
        latitude=lat,
        longitude=lng,
        radius_meters=radius_meters,
        category=category,
        include_expired=include_expired,
        include_demo=include_demo,
        db=db,
    )


@router.patch(
    "/{report_id}/status",
    response_model=CommunityReportResponse,
    status_code=status.HTTP_200_OK,
    summary="Update report status (requires moderator authorization)",
)
def update_report_status(
    report_id: str,
    request: ReportStatusUpdateRequest,
    x_moderator_token: Optional[str] = Header(default=None, alias="X-Moderator-Token"),
    db: Optional[Session] = Depends(get_optional_db),
):
    """Transitions status between Pending, Reviewed, and Resolved with moderation guard."""
    try:
        return CommunityReportsService.update_report_status(
            report_id=report_id,
            new_status=request.status,
            moderator_token=x_moderator_token,
            moderation_note=request.moderation_note,
            db=db,
        )
    except PermissionError as e:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail=str(e))
    except KeyError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))
