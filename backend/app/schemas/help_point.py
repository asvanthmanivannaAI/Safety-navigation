"""
Pydantic schemas for Stage 9 – Nearby Help Points (OpenStreetMap Police & Hospitals).
"""
from typing import List, Literal, Optional
from pydantic import BaseModel, Field

HelpPointCategoryLiteral = Literal["Police Station", "Hospital"]


class HelpPointItem(BaseModel):
    osm_id: str
    name: str
    category: HelpPointCategoryLiteral
    latitude: float
    longitude: float
    distance_meters: float
    location_text: str
    opening_hours: Optional[str] = None
    source: str = "OpenStreetMap"
    is_verified_open: bool = Field(
        False,
        description="SafeRoute does not guarantee real-time staffing or opening status.",
    )


class NearbyHelpPointsResponse(BaseModel):
    places: List[HelpPointItem]
    total_count: int
    radius_meters: float
    data_available: bool
    source_notice: str
    error_message: Optional[str] = None
