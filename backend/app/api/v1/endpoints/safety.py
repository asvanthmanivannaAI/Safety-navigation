"""
Safety Scoring Endpoints for SafeRoute (Stage 6 & Stage 7)
"""
from fastapi import APIRouter, HTTPException, status
from app.schemas.safety_score import (
    SafetyScoreRequest,
    SafetyScoreResponse,
    ScoringMethodologyResponse,
    RouteComparisonRequest,
    RouteComparisonResponse,
)
from app.services.safety_scoring import (
    SafetyScoringEngine,
    DISCLAIMER_TEXT,
)

router = APIRouter()

@router.post(
    "/score-route",
    response_model=SafetyScoreResponse,
    status_code=status.HTTP_200_OK,
    summary="Calculate AI-based safety score for a single walking route",
    description="Evaluates street lighting, community reports, road characteristics, and emergency proximity.",
)
def calculate_route_safety(request: SafetyScoreRequest):
    """
    Evaluates the safety of a pedestrian walking route based on decoded coordinates,
    distance, duration, and contextual safety factors.
    """
    if not request.coordinates:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="At least one route coordinate is required for safety evaluation.",
        )

    try:
        response = SafetyScoringEngine.evaluate(request)
        return response
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Safety scoring failed: {str(e)}",
        )

@router.post(
    "/compare-routes",
    response_model=RouteComparisonResponse,
    status_code=status.HTTP_200_OK,
    summary="Compare multiple alternative walking routes and recommend the safest",
    description="Scores all alternative paths, compares safety, distance, and duration, and selects the recommended route.",
)
def compare_and_recommend_routes(request: RouteComparisonRequest):
    """
    Evaluates alternative routes, compares safety scores and travel time,
    and returns ranked route options with the recommended selection (Stage 7).
    """
    if not request.routes:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="At least one route option must be provided for comparison.",
        )

    try:
        response = SafetyScoringEngine.compare_and_recommend(request)
        return response
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Route comparison failed: {str(e)}",
        )

@router.get(
    "/methodology",
    response_model=ScoringMethodologyResponse,
    status_code=status.HTTP_200_OK,
    summary="Retrieve transparent scoring formula and factor weights",
)
def get_scoring_methodology():
    """
    Returns the transparent rule-based formula, individual factor weights,
    and simulation disclaimers powering SafeRoute's safety index.
    """
    return ScoringMethodologyResponse(
        model_name="SafeRoute Rule-Based Pedestrian Safety Index",
        version="1.0.0",
        formula="CompositeScore = Sum(FactorScore_i * Weight_i), where Sum(Weights) = 1.0",
        factors=SafetyScoringEngine.FACTOR_DEFINITIONS,
        risk_thresholds={
            "Low Risk": "Score >= 75 (Green #00A896)",
            "Medium Risk": "50 <= Score < 75 (Amber #F59E0B)",
            "High Risk": "Score < 50 (Red #E63946)",
        },
        disclaimer=DISCLAIMER_TEXT,
    )

@router.get("/status")
def get_safety_service_status():
    """Status check for safety scoring engine"""
    return {
        "status": "operational",
        "service": "AI Safety Scoring Engine",
        "factors_configured": len(SafetyScoringEngine.FACTOR_DEFINITIONS),
        "disclaimer_active": True,
    }
