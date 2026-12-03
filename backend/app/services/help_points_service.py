"""
Nearby Help Points Service (Stage 9).
Queries genuine OpenStreetMap Overpass API servers (with mirror fallback) and
OpenStreetMap Nominatim bounded amenity search when Overpass is overloaded or times out.
Never invents or fabricates emergency locations if data is missing or unavailable.
"""
import asyncio
import math
from typing import List, Optional
import httpx

from app.core.config import settings
from app.schemas.help_point import HelpPointItem, NearbyHelpPointsResponse
from app.services.community_reports_service import haversine_meters

OSM_SOURCE_NOTICE = (
    "Locations sourced from OpenStreetMap contributors. SafeRoute cannot verify "
    "whether any police station or hospital is currently open, staffed, or accessible."
)
NOMINATIM_SEARCH_URL = "https://nominatim.openstreetmap.org/search"
USER_AGENT = "SafeRoute-WomenSafetyApp/1.0 (Stage9-NearbyHelp)"


class HelpPointsService:
    """Queries OpenStreetMap Overpass mirrors and Nominatim fallback for police stations and hospitals."""

    @staticmethod
    def get_overpass_endpoints() -> List[str]:
        candidates = [
            settings.OVERPASS_URL,
            "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
            "https://overpass.kumi.systems/api/interpreter",
        ]
        deduped: List[str] = []
        for url in candidates:
            if url and url not in deduped:
                deduped.append(url)
        return deduped

    @staticmethod
    def build_overpass_query(latitude: float, longitude: float, radius_meters: int) -> str:
        # Exact amenity equality uses Overpass tag index and avoids slow regex scans
        return (
            "[out:json][timeout:8];"
            "("
            f'node["amenity"="police"](around:{radius_meters},{latitude},{longitude});'
            f'way["amenity"="police"](around:{radius_meters},{latitude},{longitude});'
            f'node["amenity"="hospital"](around:{radius_meters},{latitude},{longitude});'
            f'way["amenity"="hospital"](around:{radius_meters},{latitude},{longitude});'
            ");"
            "out center 25;"
        )

    @staticmethod
    def parse_overpass_elements(
        elements: list,
        origin_lat: float,
        origin_lng: float,
        category_filter: Optional[str] = None,
    ) -> List[HelpPointItem]:
        items: List[HelpPointItem] = []
        seen_ids = set()

        for el in elements:
            tags = el.get("tags") or {}
            amenity = tags.get("amenity", "")
            if amenity == "police":
                category = "Police Station"
            elif amenity == "hospital":
                category = "Hospital"
            else:
                continue

            if category_filter and category_filter.lower() not in (amenity, category.lower()):
                continue

            lat = el.get("lat")
            lon = el.get("lon")
            if lat is None or lon is None:
                center = el.get("center") or {}
                lat = center.get("lat")
                lon = center.get("lon")
            if lat is None or lon is None:
                continue

            osm_id = f"{el.get('type', 'node')}/{el.get('id', '')}"
            if osm_id in seen_ids:
                continue
            seen_ids.add(osm_id)

            raw_name = (tags.get("name") or "").strip()
            name = raw_name if raw_name else f"Unnamed {category} (OSM)"

            addr_parts = [
                tags.get("addr:housenumber"),
                tags.get("addr:street"),
                tags.get("addr:suburb"),
                tags.get("addr:city"),
            ]
            cleaned_addr = ", ".join(p.strip() for p in addr_parts if p and p.strip())
            location_text = (
                cleaned_addr
                if cleaned_addr
                else f"Coordinates: {float(lat):.5f}, {float(lon):.5f}"
            )

            dist = haversine_meters(origin_lat, origin_lng, float(lat), float(lon))
            items.append(
                HelpPointItem(
                    osm_id=osm_id,
                    name=name,
                    category=category,  # type: ignore[arg-type]
                    latitude=float(lat),
                    longitude=float(lon),
                    distance_meters=round(dist, 1),
                    location_text=location_text,
                    opening_hours=tags.get("opening_hours"),
                    source="OpenStreetMap",
                    is_verified_open=False,
                )
            )

        items.sort(key=lambda p: p.distance_meters)
        return items

    @staticmethod
    def parse_nominatim_items(
        raw_items: list,
        origin_lat: float,
        origin_lng: float,
        expected_type: str,
    ) -> List[HelpPointItem]:
        """Parses genuine OpenStreetMap Nominatim entries for 'police' or 'hospital'."""
        category = "Police Station" if expected_type == "police" else "Hospital"
        items: List[HelpPointItem] = []
        seen_ids = set()

        for raw in raw_items:
            if raw.get("category") != "amenity" or raw.get("type") != expected_type:
                continue
            try:
                lat = float(raw["lat"])
                lon = float(raw["lon"])
            except (KeyError, TypeError, ValueError):
                continue

            osm_id = f"{raw.get('osm_type', 'node')}/{raw.get('osm_id', raw.get('place_id', ''))}"
            if osm_id in seen_ids:
                continue
            seen_ids.add(osm_id)

            display = (raw.get("display_name") or "").strip()
            raw_name = (raw.get("name") or "").strip()
            if not raw_name and display:
                raw_name = display.split(",")[0].strip()
            name = raw_name if raw_name else f"Unnamed {category} (OSM)"

            addr = raw.get("address") or {}
            addr_parts = [addr.get("road"), addr.get("suburb"), addr.get("city") or addr.get("town")]
            cleaned_addr = ", ".join(p.strip() for p in addr_parts if isinstance(p, str) and p.strip())
            if not cleaned_addr and display:
                parts = [p.strip() for p in display.split(",") if p.strip()]
                cleaned_addr = ", ".join(parts[1:4]) if len(parts) > 1 else display
            location_text = cleaned_addr if cleaned_addr else f"Coordinates: {lat:.5f}, {lon:.5f}"

            dist = haversine_meters(origin_lat, origin_lng, lat, lon)
            items.append(
                HelpPointItem(
                    osm_id=osm_id,
                    name=name,
                    category=category,  # type: ignore[arg-type]
                    latitude=lat,
                    longitude=lon,
                    distance_meters=round(dist, 1),
                    location_text=location_text,
                    opening_hours=None,
                    source="OpenStreetMap (Nominatim)",
                    is_verified_open=False,
                )
            )

        return items

    @classmethod
    async def _query_nominatim_fallback(
        cls,
        latitude: float,
        longitude: float,
        radius_meters: int,
        category_filter: Optional[str],
        http_client: httpx.AsyncClient,
    ) -> tuple[List[HelpPointItem], Optional[str]]:
        search_radius = max(radius_meters, 10000)
        dlat = search_radius / 111320.0
        dlng = search_radius / (111320.0 * max(0.2, math.cos(math.radians(latitude))))
        viewbox = f"{longitude - dlng:.5f},{latitude + dlat:.5f},{longitude + dlng:.5f},{latitude - dlat:.5f}"

        types_to_query: List[str] = []
        if category_filter is None or category_filter.lower() in ("police", "police station"):
            types_to_query.append("police")
        if category_filter is None or category_filter.lower() == "hospital":
            types_to_query.append("hospital")

        combined: List[HelpPointItem] = []
        seen_ids = set()
        any_success = False
        last_error: Optional[str] = None

        for idx, osm_type in enumerate(types_to_query):
            if idx > 0:
                # Respect Nominatim rate policy cleanly
                await asyncio.sleep(0.35)
            try:
                resp = await http_client.get(
                    NOMINATIM_SEARCH_URL,
                    params={
                        "q": osm_type,
                        "format": "jsonv2",
                        "addressdetails": "1",
                        "limit": "10",
                        "bounded": "1",
                        "viewbox": viewbox,
                    },
                    headers={"User-Agent": USER_AGENT, "Accept": "application/json"},
                    timeout=8.0,
                )
                if resp.status_code == 200:
                    any_success = True
                    parsed = cls.parse_nominatim_items(
                        raw_items=resp.json(),
                        origin_lat=latitude,
                        origin_lng=longitude,
                        expected_type=osm_type,
                    )
                    for p in parsed:
                        if p.osm_id not in seen_ids:
                            seen_ids.add(p.osm_id)
                            combined.append(p)
                else:
                    last_error = f"OpenStreetMap Nominatim returned HTTP {resp.status_code}."
            except httpx.TimeoutException:
                last_error = "OpenStreetMap query timed out."
            except Exception as exc:
                last_error = f"OpenStreetMap request failed: {exc}"

        combined.sort(key=lambda p: p.distance_meters)
        if any_success:
            return combined, None
        return [], last_error

    @classmethod
    async def fetch_nearby_help_points(
        cls,
        latitude: float,
        longitude: float,
        radius_meters: int = 8000,
        category_filter: Optional[str] = None,
        client: Optional[httpx.AsyncClient] = None,
    ) -> NearbyHelpPointsResponse:
        clamped_radius = max(500, min(15000, int(radius_meters)))
        query = cls.build_overpass_query(latitude, longitude, clamped_radius)
        headers = {"User-Agent": USER_AGENT, "Accept": "application/json"}

        owns_client = client is None
        http_client = client or httpx.AsyncClient()
        last_error: Optional[str] = None

        try:
            # 1. Try Overpass primary and mirror endpoints with bounded per-server timeouts
            for overpass_url in cls.get_overpass_endpoints():
                try:
                    resp = await http_client.post(
                        overpass_url,
                        data={"data": query},
                        headers=headers,
                        timeout=6.0,
                    )
                    if resp.status_code == 200:
                        payload = resp.json()
                        elements = payload.get("elements") or []
                        places = cls.parse_overpass_elements(
                            elements=elements,
                            origin_lat=latitude,
                            origin_lng=longitude,
                            category_filter=category_filter,
                        )
                        return NearbyHelpPointsResponse(
                            places=places,
                            total_count=len(places),
                            radius_meters=float(clamped_radius),
                            data_available=True,
                            source_notice=OSM_SOURCE_NOTICE,
                            error_message=None,
                        )
                    last_error = f"OpenStreetMap Overpass returned HTTP {resp.status_code}."
                except httpx.TimeoutException:
                    last_error = "OpenStreetMap Overpass query timed out."
                except Exception as exc:
                    last_error = f"Unable to reach OpenStreetMap Overpass: {exc}"

            # 2. Fallback to genuine OpenStreetMap Nominatim bounded amenity query
            nom_places, nom_err = await cls._query_nominatim_fallback(
                latitude=latitude,
                longitude=longitude,
                radius_meters=clamped_radius,
                category_filter=category_filter,
                http_client=http_client,
            )
            if nom_err is None:
                return NearbyHelpPointsResponse(
                    places=nom_places,
                    total_count=len(nom_places),
                    radius_meters=float(clamped_radius),
                    data_available=True,
                    source_notice=OSM_SOURCE_NOTICE,
                    error_message=None,
                )

            return NearbyHelpPointsResponse(
                places=[],
                total_count=0,
                radius_meters=float(clamped_radius),
                data_available=False,
                source_notice=OSM_SOURCE_NOTICE,
                error_message=nom_err or last_error or "OpenStreetMap help points are temporarily unavailable.",
            )
        finally:
            if owns_client:
                await http_client.aclose()
