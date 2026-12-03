"""
Nearby Help Points Endpoints (Stage 9).
"""
from typing import Optional
from fastapi import APIRouter, Query, status

from app.schemas.help_point import NearbyHelpPointsResponse
from app.services.help_points_service import HelpPointsService

router = APIRouter()


@router.get(
    "/nearby",
    response_model=NearbyHelpPointsResponse,
    status_code=status.HTTP_200_OK,
    summary="Fetch nearby police stations and hospitals from OpenStreetMap",
)
async def get_nearby_help_points(
    lat: float = Query(..., ge=-90.0, le=90.0, description="User latitude"),
    lng: float = Query(..., ge=-180.0, le=180.0, description="User longitude"),
    radius_meters: int = Query(8000, ge=500, le=15000, description="Search radius in meters"),
    category: Optional[str] = Query(None, description="Optional filter: 'police' or 'hospital'"),
):
    return await HelpPointsService.fetch_nearby_help_points(
        latitude=lat,
        longitude=lng,
        radius_meters=radius_meters,
        category_filter=category,
    )
