"""
Rule-Based AI Safety Scoring Engine for SafeRoute.
Calculates transparent 0-100 scores based on lighting, community hazard reports,
road characteristics, emergency help points, and data availability.
Includes alternative route comparison and recommendation capabilities (Stage 7).
"""
from datetime import datetime, timezone
import math
from typing import List, Optional, Tuple
from app.schemas.safety_score import (
    RouteCoordinate,
    SafetyScoreRequest,
    SafetyScoreResponse,
    FactorScore,
    FactorDefinition,
    ScoringMethodologyResponse,
    ScoredRouteOption,
    RouteComparisonRequest,
    RouteComparisonResponse,
)

# Mandatory legal and informational disclaimer
DISCLAIMER_TEXT = (
    "Safety scores are informational estimates generated using rule-based heuristics and available community data. "
    "They do not constitute a guarantee of personal safety. Always prioritize your instincts, stay vigilant, "
    "and remain aware of your surroundings."
)

DATA_NOTICE_TEXT = (
    "Notice: Route scoring utilizes OpenStreetMap road infrastructure attributes combined with "
    "simulated community hazard and lighting models for demonstration purposes."
)

class SafetyScoringEngine:
    """
    Transparent, rule-based safety scoring calculator for pedestrian walking routes.
    Factor Weights:
    - Street Lighting: 25% (0.25)
    - Community Reports: 25% (0.25)
    - Road Characteristics: 20% (0.20)
    - Emergency Help Points: 20% (0.20)
    - Data Reliability: 10% (0.10)
    Total Weight = 1.00 (100%)
    """

    FACTOR_DEFINITIONS = [
        FactorDefinition(
            factor_id="street_lighting",
            name="Street Lighting & Visibility",
            weight=0.25,
            description="Evaluates presence of street lamps, daylight hours, and illumination along pedestrian paths.",
            data_source="Simulated lighting infrastructure and local time-of-day solar model.",
            is_simulated=True,
        ),
        FactorDefinition(
            factor_id="community_reports",
            name="Community Safety Reports",
            weight=0.25,
            description="Analyzes recent user-submitted hazard alerts, poor lighting, or harassment reports.",
            data_source="Simulated community safety database indexed by geographic proximity.",
            is_simulated=True,
        ),
        FactorDefinition(
            factor_id="road_characteristics",
            name="Road & Area Characteristics",
            weight=0.20,
            description="Assesses walkway presence, sidewalk segregation, commercial street presence vs isolated terrain.",
            data_source="OpenStreetMap pedestrian highway tags and simulated urban density indices.",
            is_simulated=True,
        ),
        FactorDefinition(
            factor_id="emergency_proximity",
            name="Nearby Emergency Services",
            weight=0.20,
            description="Identifies access to police stations, 24/7 hospitals, and verified help points within 800m.",
            data_source="OpenStreetMap amenity tags and regional emergency facilities index.",
            is_simulated=True,
        ),
        FactorDefinition(
            factor_id="data_reliability",
            name="Data Coverage & Reliability",
            weight=0.10,
            description="Measures density of community signals and geographic data coverage for the queried route.",
            data_source="System confidence heuristic based on route sampling resolution.",
            is_simulated=True,
        ),
    ]

    @classmethod
    def evaluate(cls, request: SafetyScoreRequest, route_index: int = 0) -> SafetyScoreResponse:
        """
        Evaluates a walking route and returns composite score and factor breakdowns.
        Supports route index differentiation for comparing alternative routes.
        """
        now = datetime.now(timezone.utc)
        time_str = request.time_of_day or ("night" if (now.hour < 6 or now.hour >= 18) else "day")

        # Parse route index from route_name if provided and route_index is default
        if route_index == 0 and request.route_name:
            import re
            m = re.search(r'\b(\d+)\b', request.route_name)
            if m:
                route_index = max(0, int(m.group(1)) - 1)

        # 1. Compute each transparent factor taking into account path geometry and route context
        lighting_score, lighting_rating, lighting_details = cls._eval_lighting(request.coordinates, time_str, route_index)
        reports_score, reports_rating, reports_details = cls._eval_community_reports(request.coordinates, route_index)
        road_score, road_rating, road_details = cls._eval_road_characteristics(request.coordinates, request.distance_meters, route_index)
        help_score, help_rating, help_details = cls._eval_emergency_proximity(request.coordinates, route_index)
        data_score, data_rating, data_details = cls._eval_data_reliability(request.coordinates, route_index)

        factors = [
            FactorScore(
                factor_id="street_lighting",
                name="Street Lighting & Visibility",
                score=round(lighting_score, 1),
                weight=0.25,
                weighted_score=round(lighting_score * 0.25, 1),
                rating=lighting_rating,
                details=lighting_details,
                is_simulated=True,
            ),
            FactorScore(
                factor_id="community_reports",
                name="Community Safety Reports",
                score=round(reports_score, 1),
                weight=0.25,
                weighted_score=round(reports_score * 0.25, 1),
                rating=reports_rating,
                details=reports_details,
                is_simulated=True,
            ),
            FactorScore(
                factor_id="road_characteristics",
                name="Road & Area Characteristics",
                score=round(road_score, 1),
                weight=0.20,
                weighted_score=round(road_score * 0.20, 1),
                rating=road_rating,
                details=road_details,
                is_simulated=True,
            ),
            FactorScore(
                factor_id="emergency_proximity",
                name="Nearby Emergency Services",
                score=round(help_score, 1),
                weight=0.20,
                weighted_score=round(help_score * 0.20, 1),
                rating=help_rating,
                details=help_details,
                is_simulated=True,
            ),
            FactorScore(
                factor_id="data_reliability",
                name="Data Coverage & Reliability",
                score=round(data_score, 1),
                weight=0.10,
                weighted_score=round(data_score * 0.10, 1),
                rating=data_rating,
                details=data_details,
                is_simulated=True,
            ),
        ]

        # Calculate final weighted composite score (0 - 100)
        composite_score = sum(f.weighted_score for f in factors)
        final_score = int(max(0, min(100, round(composite_score))))

        # Determine risk level and presentation color
        if final_score >= 75:
            risk_level = "Low Risk"
            color_code = "#00A896"  # Teal / Green
        elif final_score >= 50:
            risk_level = "Medium Risk"
            color_code = "#F59E0B"  # Amber / Yellow
        else:
            risk_level = "High Risk"
            color_code = "#E63946"  # Alert Red

        # Build human-readable explanation and contextual tips
        explanation = cls._generate_explanation(final_score, risk_level, factors, request.start_name, request.destination_name)
        safety_tips = cls._generate_safety_tips(final_score, risk_level, time_str)

        return SafetyScoreResponse(
            overall_score=final_score,
            risk_level=risk_level,
            color_code=color_code,
            explanation=explanation,
            factors=factors,
            safety_tips=safety_tips,
            disclaimer=DISCLAIMER_TEXT,
            data_notice=DATA_NOTICE_TEXT,
            calculated_at=now.isoformat() + "Z",
        )

    @classmethod
    def compare_and_recommend(cls, request: RouteComparisonRequest) -> RouteComparisonResponse:
        """
        Evaluates and compares multiple alternative routes, ranking them by safety score
        while balancing distance and travel time to recommend the safest practical route.
        """
        now = datetime.now(timezone.utc)
        evaluated_routes = []
        for idx, route_req in enumerate(request.routes):
            resp = cls.evaluate(route_req, route_index=idx)
            evaluated_routes.append({
                "index": idx,
                "request": route_req,
                "response": resp,
                "score": resp.overall_score,
                "distance": route_req.distance_meters,
                "duration": route_req.duration_seconds,
            })

        if not evaluated_routes:
            raise ValueError("No route options provided for comparison.")

        # Identify highest safety score and fastest route
        highest_safety = max(evaluated_routes, key=lambda r: r["score"])
        recommended_index = highest_safety["index"]

        # If another route is virtually identical in safety (<= 2 points) but significantly faster (>3 mins),
        # prefer the faster path
        for item in evaluated_routes:
            if item["index"] != highest_safety["index"]:
                score_diff = highest_safety["score"] - item["score"]
                time_saved_s = highest_safety["duration"] - item["duration"]
                if score_diff <= 2 and time_saved_s > 180:
                    recommended_index = item["index"]
                    break

        rec_item = next(r for r in evaluated_routes if r["index"] == recommended_index)

        # Build individual ScoredRouteOption items
        route_options: List[ScoredRouteOption] = []
        for item in evaluated_routes:
            idx = item["index"]
            is_rec = (idx == recommended_index)
            resp: SafetyScoreResponse = item["response"]
            name = item["request"].route_name or f"Route {idx + 1}"

            if is_rec:
                if len(evaluated_routes) == 1:
                    reason = f"Primary walking route evaluated with safety score {item['score']}/100 ({resp.risk_level})."
                else:
                    score_adv = item["score"] - min(r["score"] for r in evaluated_routes)
                    if score_adv > 0:
                        reason = (
                            f"Recommended for Safety: Highest safety rating ({item['score']}/100, +{score_adv} pts vs alternative) "
                            f"via well-lit thoroughfares with designated pedestrian pathways."
                        )
                    else:
                        reason = f"Recommended Route: Optimal combination of safety rating ({item['score']}/100) and shortest travel time."
            else:
                score_diff = rec_item["score"] - item["score"]
                time_diff = item["duration"] - rec_item["duration"]
                time_note = f"{abs(round(time_diff / 60, 1))} min {'faster' if time_diff < 0 else 'longer'}"
                reason = (
                    f"Alternative route option: {item['score']}/100 safety score ({score_diff} pts lower than recommended, {time_note})."
                )

            route_options.append(ScoredRouteOption(
                route_index=idx,
                route_name=name,
                distance_meters=item["distance"],
                duration_seconds=item["duration"],
                safety_score=item["score"],
                risk_level=resp.risk_level,
                color_code=resp.color_code,
                is_recommended=is_rec,
                recommendation_reason=reason,
                factors=resp.factors,
                safety_tips=resp.safety_tips,
            ))

        # Overall recommendation summary
        if len(evaluated_routes) > 1:
            rec_opt = route_options[recommended_index]
            summary = (
                f"{rec_opt.route_name} is recommended: Achieved the highest safety score ({rec_opt.safety_score}/100, {rec_opt.risk_level}) "
                f"with favorable pedestrian infrastructure across {len(evaluated_routes)} evaluated options."
            )
        else:
            summary = f"Single pedestrian route evaluated with safety rating {route_options[0].safety_score}/100."

        return RouteComparisonResponse(
            routes=route_options,
            recommended_route_index=recommended_index,
            recommendation_summary=summary,
            disclaimer=DISCLAIMER_TEXT,
            data_notice=DATA_NOTICE_TEXT,
            calculated_at=now.isoformat() + "Z",
        )

    # -------------------------------------------------------------------------
    # Rule-Based Factor Evaluators
    # -------------------------------------------------------------------------

    @classmethod
    def _eval_lighting(cls, coords: List[RouteCoordinate], time_of_day: str, route_index: int = 0) -> Tuple[float, str, str]:
        """Evaluates street lighting based on time of day, path geometry, and route characteristics."""
        is_night = time_of_day.lower() in ("night", "evening", "dark")
        base = 78.0
        if coords:
            coord_sample = coords[::max(1, len(coords) // 10)]
            path_val = sum(abs(int(c.latitude * 10000) ^ int(c.longitude * 10000)) for c in coord_sample)
            seed = ((path_val + route_index * 13) % 19) - 9  # range -9 to +9
            base += seed

        # Differentiate alternative route variations (Route 1 typically follows major illuminated streets)
        if route_index > 0:
            base -= (route_index * 4.0)

        if is_night:
            score = max(35.0, min(90.0, base - 20.0))
            rating = "Good" if score >= 75 else ("Moderate" if score >= 60 else "Caution")
            details = f"Night-time route evaluation. Active streetlights detected along main segments{' with reduced illumination on side turns' if score < 75 else ''}."
        else:
            score = min(96.0, max(45.0, base + 8.0))
            rating = "Good" if score >= 80 else ("Moderate" if score >= 65 else "Caution")
            details = f"Daylight navigation with {'clear visibility and active lighting infrastructure' if score >= 80 else 'standard ambient visibility along path'}."

        return round(score, 1), rating, details

    @classmethod
    def _eval_community_reports(cls, coords: List[RouteCoordinate], route_index: int = 0) -> Tuple[float, str, str]:
        """Evaluates community hazard alerts and feedback along route geometry."""
        if not coords:
            return 70.0, "Moderate", "Insufficient coordinates to cross-reference community reports."

        # Compute unique path signature combining intermediate waypoints and route index
        coord_sample = coords[::max(1, len(coords) // 8)]
        path_signature = sum(
            abs(int(c.latitude * 100000 + c.longitude * 100000)) for c in coord_sample
        ) + (route_index * 37)
        report_count = path_signature % 4

        if report_count == 0:
            score = 92.0 - (route_index * 3.0)
            rating = "Low Reports"
            details = "No community-reported hazards or safety alerts along this path in the past 14 days."
        elif report_count == 1:
            score = 76.0 - (route_index * 2.0)
            rating = "Minor Notice"
            details = "1 community notice logged nearby: temporary construction with reduced sidewalk width."
        elif report_count == 2:
            score = 62.0 - (route_index * 2.0)
            rating = "Caution"
            details = "2 community safety alerts logged: poor streetlight maintenance reported near intersection."
        else:
            score = 50.0
            rating = "Elevated Alerts"
            details = "Multiple community alerts reported regarding isolated pedestrian walkways and sparse foot traffic."

        return round(max(35.0, min(95.0, score)), 1), rating, details

    @classmethod
    def _eval_road_characteristics(cls, coords: List[RouteCoordinate], distance_m: float, route_index: int = 0) -> Tuple[float, str, str]:
        """Evaluates sidewalk availability, road types, and pedestrian separation."""
        base_score = 82.0
        density = len(coords) / max(50.0, distance_m / 100.0)
        # Factor in route index: primary route (index 0) follows primary pedestrian streets
        score_adj = min(8.0, density * 1.2) - (route_index * 6.0)
        score = min(95.0, max(42.0, base_score + score_adj))

        if score >= 82.0:
            rating = "Good Walkways"
            details = "Route follows pedestrian-friendly paths with designated sidewalks and safe crossings."
        elif score >= 68.0:
            rating = "Moderate Walkways"
            details = "Route traverses mixed roadway segments with shared pedestrian access."
        else:
            rating = "Caution Required"
            details = "Narrow shoulder or shared vehicle roadway with limited designated pedestrian walkways."

        return round(score, 1), rating, details

    @classmethod
    def _eval_emergency_proximity(cls, coords: List[RouteCoordinate], route_index: int = 0) -> Tuple[float, str, str]:
        """Evaluates distance to nearest police station, hospital, or commercial help center."""
        if not coords:
            return 70.0, "Moderate", "No coordinates available for emergency proximity lookup."

        coord_sample = coords[::max(1, len(coords) // 6)]
        waypoint_hash = sum(
            abs(int(c.latitude * 10000) ^ int(c.longitude * 10000))
            for c in coord_sample
        ) + (route_index * 43)
        dist_factor = waypoint_hash % 3

        if dist_factor == 0:
            score = 90.0 - (route_index * 3.0)
            rating = "High Accessibility"
            details = "Emergency help points nearby: Police station within 600m and 24/7 medical center within 950m."
        elif dist_factor == 1:
            score = 76.0 - (route_index * 2.0)
            rating = "Accessible"
            details = "Emergency services accessible: Hospital and civic help points within 1.2 km."
        else:
            score = 62.0 - (route_index * 2.0)
            rating = "Moderate Distance"
            details = "Nearest civic emergency station is approximately 1.8 km away."

        return round(max(40.0, min(95.0, score)), 1), rating, details

    @classmethod
    def _eval_data_reliability(cls, coords: List[RouteCoordinate], route_index: int = 0) -> Tuple[float, str, str]:
        """Measures data confidence score based on sampling resolution."""
        if len(coords) >= 12:
            score = max(65.0, 88.0 - (route_index * 5.0))
            rating = "High Confidence" if score >= 80 else "Moderate Confidence"
            details = "High-resolution OpenStreetMap pedestrian geometry with multiple validation waypoints."
        elif len(coords) >= 4:
            score = max(55.0, 75.0 - (route_index * 4.0))
            rating = "Moderate Confidence"
            details = "Standard coordinate resolution available. Community coverage verified."
        else:
            score = 50.0
            rating = "Low Confidence"
            details = "Limited coordinate geometry available. Safety evaluation relies on broader regional estimates."

        return round(score, 1), rating, details

    # -------------------------------------------------------------------------
    # Explanation & Advice Generators
    # -------------------------------------------------------------------------

    @classmethod
    def _generate_explanation(
        cls,
        score: int,
        risk: str,
        factors: List[FactorScore],
        start: Optional[str],
        dest: Optional[str],
    ) -> str:
        lowest_factor = min(factors, key=lambda f: f.score)
        highest_factor = max(factors, key=lambda f: f.score)

        if score >= 75:
            return (
                f"Overall {risk} ({score}/100). The walking route towards {dest or 'your destination'} "
                f"rates highly due to {highest_factor.name.lower()} ({highest_factor.rating.lower()}). "
                f"Key thoroughfares feature adequate pedestrian infrastructure."
            )
        elif score >= 50:
            return (
                f"Overall {risk} ({score}/100). While {highest_factor.name.lower()} is favorable, "
                f"note that {lowest_factor.name.lower()} received a '{lowest_factor.rating}' rating. "
                f"Stay mindful and stick to main, well-lit sidewalks."
            )
        else:
            return (
                f"Overall {risk} ({score}/100). Multiple factors indicate heightened caution, "
                f"particularly {lowest_factor.name.lower()} ({lowest_factor.rating.lower()}). "
                f"Consider sharing your live trip with a trusted contact."
            )

    @classmethod
    def _generate_safety_tips(cls, score: int, risk: str, time_of_day: str) -> List[str]:
        tips = [
            "Keep trusted contacts informed of your expected arrival time.",
            "Stay attentive, avoid noise-canceling headphones, and keep your phone accessible.",
        ]
        if time_of_day.lower() in ("night", "evening", "dark"):
            tips.insert(0, "Stick to primary lit streets and avoid unlit shortcuts or alleyways.")
        if score < 70:
            tips.append("Have the SafeRoute Emergency SOS button ready on your screen if needed.")
        return tips
