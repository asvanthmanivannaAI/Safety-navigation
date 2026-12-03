"""
Pydantic schemas for AI-based Safety Scoring and Route Recommendations (Stage 6 & Stage 7)
"""
from typing import List, Optional
from pydantic import BaseModel, Field

class RouteCoordinate(BaseModel):
    latitude: float = Field(..., ge=-90.0, le=90.0, description="Latitude in decimal degrees")
    longitude: float = Field(..., ge=-180.0, le=180.0, description="Longitude in decimal degrees")

class SafetyScoreRequest(BaseModel):
    coordinates: List[RouteCoordinate] = Field(..., min_length=1, description="Decoded polyline coordinates")
    distance_meters: float = Field(0.0, ge=0.0, description="Total walking route distance in meters")
    duration_seconds: float = Field(0.0, ge=0.0, description="Estimated walking duration in seconds")
    start_name: Optional[str] = Field("Current Location", description="Starting waypoint name")
    destination_name: Optional[str] = Field("Destination", description="Destination waypoint name")
    time_of_day: Optional[str] = Field(None, description="'day', 'night', or ISO timestamp")
    route_name: Optional[str] = Field(None, description="Optional route label, e.g. 'Route 1'")

class FactorScore(BaseModel):
    factor_id: str = Field(..., description="Unique factor identifier")
    name: str = Field(..., description="Human-readable factor title")
    score: float = Field(..., ge=0.0, le=100.0, description="Factor score out of 100")
    weight: float = Field(..., ge=0.0, le=1.0, description="Weight contribution (0.0 - 1.0)")
    weighted_score: float = Field(..., description="Calculated contribution to final score")
    rating: str = Field(..., description="Qualitative evaluation, e.g. Good, Moderate, Caution")
    details: str = Field(..., description="Contextual explanation of factor evaluation")
    is_simulated: bool = Field(True, description="Indicates if factor data is simulated/sample")

class SafetyScoreResponse(BaseModel):
    overall_score: int = Field(..., ge=0, le=100, description="Final composite safety score (0 - 100)")
    risk_level: str = Field(..., description="'Low Risk', 'Medium Risk', or 'High Risk'")
    color_code: str = Field(..., description="Hex color representing risk level")
    explanation: str = Field(..., description="Concise human-readable route safety summary")
    factors: List[FactorScore] = Field(..., description="Breakdown of individual scoring factors")
    safety_tips: List[str] = Field(..., description="Contextual safety advice for the route")
    disclaimer: str = Field(..., description="Mandatory safety advisory disclaimer")
    data_notice: str = Field(..., description="Data provenance and simulation notice")
    calculated_at: str = Field(..., description="ISO 8601 timestamp of calculation")

class FactorDefinition(BaseModel):
    factor_id: str
    name: str
    weight: float
    description: str
    data_source: str
    is_simulated: bool

class ScoringMethodologyResponse(BaseModel):
    model_name: str
    version: str
    formula: str
    factors: List[FactorDefinition]
    risk_thresholds: dict
    disclaimer: str

# ---------------------------------------------------------------------------
# Stage 7: Route Comparison and Recommendation Models
# ---------------------------------------------------------------------------

class ScoredRouteOption(BaseModel):
    route_index: int = Field(..., description="Zero-based index of the route")
    route_name: str = Field(..., description="Display label, e.g. 'Route 1' or 'Route 2'")
    distance_meters: float = Field(..., description="Route distance in meters")
    duration_seconds: float = Field(..., description="Route duration in seconds")
    safety_score: int = Field(..., ge=0, le=100, description="Composite safety score (0-100)")
    risk_level: str = Field(..., description="'Low Risk', 'Medium Risk', or 'High Risk'")
    color_code: str = Field(..., description="Hex color representing safety risk")
    is_recommended: bool = Field(False, description="True if selected as the optimal/safest recommendation")
    recommendation_reason: str = Field(..., description="Explanation of why this route is or is not recommended")
    factors: List[FactorScore] = Field(..., description="Detailed factor score breakdown")
    safety_tips: List[str] = Field(..., description="Contextual safety recommendations")

class RouteComparisonRequest(BaseModel):
    routes: List[SafetyScoreRequest] = Field(..., min_length=1, description="List of alternative routes to compare")

class RouteComparisonResponse(BaseModel):
    routes: List[ScoredRouteOption] = Field(..., description="Evaluated alternative routes with safety scores")
    recommended_route_index: int = Field(..., description="Index of the recommended route")
    recommendation_summary: str = Field(..., description="Executive summary explaining the recommended choice")
    disclaimer: str = Field(..., description="Mandatory safety advisory disclaimer")
    data_notice: str = Field(..., description="Data provenance and simulation notice")
    calculated_at: str = Field(..., description="ISO 8601 timestamp of calculation")
