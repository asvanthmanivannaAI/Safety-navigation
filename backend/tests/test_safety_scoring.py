"""
Backend Unit and Integration Tests for AI-Based Safety Scoring & Recommendations (Stage 6 & Stage 7)
"""
import pytest
from fastapi.testclient import TestClient
from app.main import app
from app.schemas.safety_score import (
    SafetyScoreRequest,
    RouteCoordinate,
    RouteComparisonRequest,
)
from app.services.safety_scoring import (
    SafetyScoringEngine,
    DISCLAIMER_TEXT,
    DATA_NOTICE_TEXT,
)

client = TestClient(app)

SAMPLE_COORDINATES_A = [
    RouteCoordinate(latitude=12.9716, longitude=77.5946),
    RouteCoordinate(latitude=12.9730, longitude=77.5980),
    RouteCoordinate(latitude=12.9750, longitude=77.6090),
    RouteCoordinate(latitude=12.9780, longitude=77.6150),
]

SAMPLE_COORDINATES_B = [
    RouteCoordinate(latitude=12.9716, longitude=77.5946),
    RouteCoordinate(latitude=12.9720, longitude=77.6020),
    RouteCoordinate(latitude=12.9740, longitude=77.6080),
    RouteCoordinate(latitude=12.9780, longitude=77.6150),
]

def test_safety_scoring_engine_composite_score():
    """Verify engine returns score between 0 and 100 with all 5 factors."""
    req = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_A,
        distance_meters=1850.0,
        duration_seconds=1480.0,
        start_name="Current GPS Location",
        destination_name="MG Road Metro",
        time_of_day="day",
    )
    result = SafetyScoringEngine.evaluate(req)

    assert 0 <= result.overall_score <= 100
    assert result.risk_level in ("Low Risk", "Medium Risk", "High Risk")
    assert len(result.factors) == 5

    # Check weights sum to 1.0
    total_weight = sum(f.weight for f in result.factors)
    assert abs(total_weight - 1.0) < 0.001

    # Check each factor has valid bounds
    for factor in result.factors:
        assert 0.0 <= factor.score <= 100.0
        assert 0.0 <= factor.weighted_score <= 100.0
        assert factor.is_simulated is True
        assert len(factor.details) > 0

    # Verify disclaimer and simulated data notices
    assert DISCLAIMER_TEXT == result.disclaimer
    assert DATA_NOTICE_TEXT == result.data_notice
    assert len(result.safety_tips) >= 2

def test_day_vs_night_lighting_factor():
    """Night-time routes should adjust lighting visibility factor."""
    req_day = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_A,
        distance_meters=1850.0,
        duration_seconds=1480.0,
        time_of_day="day",
    )
    req_night = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_A,
        distance_meters=1850.0,
        duration_seconds=1480.0,
        time_of_day="night",
    )

    day_res = SafetyScoringEngine.evaluate(req_day)
    night_res = SafetyScoringEngine.evaluate(req_night)

    day_lighting = next(f for f in day_res.factors if f.factor_id == "street_lighting")
    night_lighting = next(f for f in night_res.factors if f.factor_id == "street_lighting")

    assert day_lighting.score > night_lighting.score
    assert "Daylight" in day_lighting.details
    assert "Night-time" in night_lighting.details

def test_api_score_route_endpoint_success():
    """Test POST /api/v1/safety/score-route returns 200 with full schema."""
    payload = {
        "coordinates": [
            {"latitude": 12.9716, "longitude": 77.5946},
            {"latitude": 12.9750, "longitude": 77.6090},
        ],
        "distance_meters": 1500.0,
        "duration_seconds": 1200.0,
        "start_name": "Origin",
        "destination_name": "Target",
        "time_of_day": "day",
    }
    response = client.post("/api/v1/safety/score-route", json=payload)
    assert response.status_code == 200
    data = response.json()

    assert "overall_score" in data
    assert "risk_level" in data
    assert "color_code" in data
    assert "factors" in data
    assert len(data["factors"]) == 5
    assert "disclaimer" in data
    assert "data_notice" in data
    assert data["overall_score"] >= 0

def test_api_score_route_empty_coordinates_validation():
    """Test POST /api/v1/safety/score-route rejects empty coordinates list."""
    payload = {
        "coordinates": [],
        "distance_meters": 500.0,
        "duration_seconds": 400.0,
    }
    response = client.post("/api/v1/safety/score-route", json=payload)
    assert response.status_code == 422

def test_api_methodology_endpoint():
    """Test GET /api/v1/safety/methodology returns transparent factor weights."""
    response = client.get("/api/v1/safety/methodology")
    assert response.status_code == 200
    data = response.json()

    assert data["model_name"] == "SafeRoute Rule-Based Pedestrian Safety Index"
    assert len(data["factors"]) == 5
    total_weights = sum(f["weight"] for f in data["factors"])
    assert abs(total_weights - 1.0) < 0.001
    assert "Low Risk" in data["risk_thresholds"]

def test_api_safety_status_endpoint():
    """Test GET /api/v1/safety/status returns operational status."""
    response = client.get("/api/v1/safety/status")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "operational"
    assert data["factors_configured"] == 5

# ---------------------------------------------------------------------------
# Stage 7 Tests: Alternative Route Comparison and Safe Route Recommendations
# ---------------------------------------------------------------------------

def test_route_comparison_engine():
    """Verify comparison engine evaluates multiple routes and flags the recommended one."""
    req_a = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_A,
        distance_meters=1980.0,
        duration_seconds=1590.0,
        route_name="Route 1 (Main Street)",
    )
    req_b = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_B,
        distance_meters=2050.0,
        duration_seconds=1640.0,
        route_name="Route 2 (Park Avenue)",
    )

    comparison_req = RouteComparisonRequest(routes=[req_a, req_b])
    result = SafetyScoringEngine.compare_and_recommend(comparison_req)

    assert len(result.routes) == 2
    assert result.recommended_route_index in (0, 1)
    assert any(r.is_recommended for r in result.routes)
    assert sum(1 for r in result.routes if r.is_recommended) == 1
    assert len(result.recommendation_summary) > 0
    assert DISCLAIMER_TEXT in result.disclaimer

def test_api_compare_routes_endpoint():
    """Test POST /api/v1/safety/compare-routes endpoint with multiple alternatives."""
    payload = {
        "routes": [
            {
                "coordinates": [
                    {"latitude": 12.9716, "longitude": 77.5946},
                    {"latitude": 12.9750, "longitude": 77.6090},
                ],
                "distance_meters": 1800.0,
                "duration_seconds": 1400.0,
                "route_name": "Route A",
            },
            {
                "coordinates": [
                    {"latitude": 12.9716, "longitude": 77.5946},
                    {"latitude": 12.9730, "longitude": 77.6020},
                    {"latitude": 12.9750, "longitude": 77.6090},
                ],
                "distance_meters": 1950.0,
                "duration_seconds": 1550.0,
                "route_name": "Route B",
            },
        ]
    }
    response = client.post("/api/v1/safety/compare-routes", json=payload)
    assert response.status_code == 200
    data = response.json()

    assert "routes" in data
    assert len(data["routes"]) == 2
    assert "recommended_route_index" in data
    assert "recommendation_summary" in data
    assert data["routes"][data["recommended_route_index"]]["is_recommended"] is True

def test_api_compare_routes_empty_validation():
    """Test POST /api/v1/safety/compare-routes rejects empty routes list."""
    payload = {"routes": []}
    response = client.post("/api/v1/safety/compare-routes", json=payload)
    assert response.status_code == 422

def test_route_comparison_distinct_factors_per_route():
    """Verify each route retains its own distinct safety score and factor scores."""
    req_a = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_A,
        distance_meters=1850.0,
        duration_seconds=1480.0,
        route_name="Route 1",
    )
    req_b = SafetyScoreRequest(
        coordinates=SAMPLE_COORDINATES_B,
        distance_meters=2100.0,
        duration_seconds=1680.0,
        route_name="Route 2",
    )

    comparison_req = RouteComparisonRequest(routes=[req_a, req_b])
    result = SafetyScoringEngine.compare_and_recommend(comparison_req)

    assert len(result.routes) == 2
    route1 = result.routes[0]
    route2 = result.routes[1]

    # Verify both routes have 5 factors
    assert len(route1.factors) == 5
    assert len(route2.factors) == 5

    # Verify factor scores are distinct between route 1 and route 2
    r1_scores = [f.score for f in route1.factors]
    r2_scores = [f.score for f in route2.factors]
    assert r1_scores != r2_scores, f"Factor scores must differ: r1={r1_scores}, r2={r2_scores}"

    # Verify each route's overall score corresponds to its own weighted factors
    for r in (route1, route2):
        computed_composite = sum(f.weighted_score for f in r.factors)
        assert abs(computed_composite - r.safety_score) <= 1.0
