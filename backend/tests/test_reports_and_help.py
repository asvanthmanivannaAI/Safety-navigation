"""
Backend Unit and Integration Tests for Stage 9 – Community Reports and Nearby Help Points.
"""
from datetime import datetime, timedelta, timezone
import httpx
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, select
from sqlalchemy.dialects import postgresql
from sqlalchemy.orm import sessionmaker

from app.core.config import settings
from app.db.base import Base
from app.db.session import get_optional_db
from app.main import app
from app.models.community_report import CommunityReport as CommunityReportModel
from app.services.community_reports_service import CommunityReportsService
from app.services.help_points_service import HelpPointsService

client = TestClient(app)


@pytest.fixture(autouse=True)
def isolated_reports_db(tmp_path):
    """Uses an isolated file-backed SQLite DB per test via get_optional_db override."""
    db_file = tmp_path / "test_reports.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False},
    )
    CommunityReportModel.__table__.create(bind=engine)
    TestingSessionLocal = sessionmaker(
        bind=engine,
        autocommit=False,
        autoflush=False,
        expire_on_commit=False,
    )

    with TestingSessionLocal() as init_db:
        CommunityReportsService.reset_to_defaults(include_demo_samples=True, db=init_db)

    def _override_db():
        db = TestingSessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_optional_db] = _override_db
    try:
        yield db_file, engine, TestingSessionLocal
    finally:
        app.dependency_overrides.pop(get_optional_db, None)
        engine.dispose()


def test_submit_and_retrieve_community_report_privacy_and_labels():
    """Verify report submission, privacy (no PII), unverified labels, and nearby retrieval."""
    payload = {
        "category": "Broken Streetlight",
        "description": "Lamp out near pedestrian subway exit.",
        "latitude": 37.4220,
        "longitude": -122.0840,
    }
    resp = client.post("/api/v1/reports", json=payload)
    assert resp.status_code == 201
    created = resp.json()

    assert created["category"] == "Broken Streetlight"
    assert created["status"] == "Pending"
    assert created["is_community_submitted"] is True
    assert created["is_verified"] is False
    assert created["is_demo_data"] is False
    assert created["is_stale"] is False
    assert created["is_expired"] is False
    # Privacy: no personal reporter fields exposed
    for forbidden_key in ("phone", "email", "reporter_name", "user_id"):
        assert forbidden_key not in created

    nearby_resp = client.get("/api/v1/reports/nearby?lat=37.4220&lng=-122.0840&radius_meters=2000")
    assert nearby_resp.status_code == 200
    nearby_data = nearby_resp.json()
    assert nearby_data["total_count"] == 1
    assert nearby_data["reports"][0]["id"] == created["id"]
    assert "not automatically verified" in nearby_data["disclaimer"].lower()


def test_report_validation_rejects_invalid_category_and_coordinates():
    """Verify invalid categories and out-of-range coordinates return 422."""
    bad_cat = client.post(
        "/api/v1/reports",
        json={"category": "Invalid Type", "latitude": 12.97, "longitude": 77.59},
    )
    assert bad_cat.status_code == 422

    bad_coord = client.post(
        "/api/v1/reports",
        json={"category": "Dark Road", "latitude": 120.0, "longitude": 77.59},
    )
    assert bad_coord.status_code == 422


def test_duplicate_report_prevention():
    """Verify duplicate same-category report within 50m & 30m returns 409 Conflict."""
    payload = {
        "category": "Dark Road",
        "description": "Unlit stretch",
        "latitude": 12.9800,
        "longitude": 77.6000,
    }
    first = client.post("/api/v1/reports", json=payload)
    assert first.status_code == 201

    duplicate = client.post("/api/v1/reports", json=payload)
    assert duplicate.status_code == 409

    # Different category at the same location is permitted
    other_cat = client.post(
        "/api/v1/reports",
        json={
            "category": "Road Obstruction",
            "latitude": 12.9800,
            "longitude": 77.6000,
        },
    )
    assert other_cat.status_code == 201


def test_stale_and_expired_reports_and_demo_labeling():
    """Verify demo sample reports carry demo/stale warnings and expired reports are filtered."""
    # Demo samples are around 12.9716, 77.5946
    resp = client.get("/api/v1/reports/nearby?lat=12.9716&lng=77.5946&radius_meters=5000")
    assert resp.status_code == 200
    data = resp.json()
    assert data["has_demo_data"] is True
    assert data["total_count"] == 2
    stale_items = [r for r in data["reports"] if r["is_stale"]]
    assert len(stale_items) == 1
    assert stale_items[0]["stale_warning"] is not None

    # Submit an already-old (expired > 7 days ago) report and ensure default nearby hides it
    old_time = (datetime.now(timezone.utc) - timedelta(days=9)).isoformat()
    old_resp = client.post(
        "/api/v1/reports",
        json={
            "category": "Other",
            "latitude": 12.9716,
            "longitude": 77.5946,
            "reported_at": old_time,
        },
    )
    assert old_resp.status_code == 201
    assert old_resp.json()["is_expired"] is True

    active_only = client.get("/api/v1/reports/nearby?lat=12.9716&lng=77.5946&radius_meters=5000")
    assert all(not r["is_expired"] for r in active_only.json()["reports"])


def test_report_status_moderation_requires_authorization():
    """Verify PATCH /reports/{id}/status enforces moderator token authorization."""
    create = client.post(
        "/api/v1/reports",
        json={"category": "Suspicious Activity", "latitude": 37.42, "longitude": -122.08},
    )
    report_id = create.json()["id"]

    # Missing token -> 403
    no_auth = client.patch(f"/api/v1/reports/{report_id}/status", json={"status": "Reviewed"})
    assert no_auth.status_code == 403

    # Wrong token -> 403
    bad_auth = client.patch(
        f"/api/v1/reports/{report_id}/status",
        json={"status": "Reviewed"},
        headers={"X-Moderator-Token": "wrong-key"},
    )
    assert bad_auth.status_code == 403

    # Valid token -> 200
    good_auth = client.patch(
        f"/api/v1/reports/{report_id}/status",
        json={"status": "Resolved"},
        headers={"X-Moderator-Token": settings.MODERATOR_KEY},
    )
    assert good_auth.status_code == 200
    assert good_auth.json()["status"] == "Resolved"

    # Unknown report ID -> 404
    missing = client.patch(
        "/api/v1/reports/does-not-exist/status",
        json={"status": "Reviewed"},
        headers={"X-Moderator-Token": settings.MODERATOR_KEY},
    )
    assert missing.status_code == 404


def test_report_persists_across_engine_restart_without_duplicate_demo_seeds(isolated_reports_db):
    """Verify submitted report and demo rows persist across simulated service restart without re-seeding duplicates."""
    db_file, first_engine, _ = isolated_reports_db
    resp = client.post(
        "/api/v1/reports",
        json={
            "category": "Harassment Concern",
            "description": "Poorly lit alley near bus bay",
            "latitude": 12.9718,
            "longitude": 77.5948,
        },
    )
    assert resp.status_code == 201
    created_id = resp.json()["id"]

    # Dispose initial engine and open a brand-new engine against the same DB file
    first_engine.dispose()
    restarted_engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False},
    )
    RestartedSession = sessionmaker(
        bind=restarted_engine,
        autocommit=False,
        autoflush=False,
        expire_on_commit=False,
    )

    def _override_restarted():
        db = RestartedSession()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_optional_db] = _override_restarted
    try:
        nearby = client.get("/api/v1/reports/nearby?lat=12.9718&lng=77.5948&radius_meters=5000")
        assert nearby.status_code == 200
        data = nearby.json()
        ids = [r["id"] for r in data["reports"]]
        assert created_id in ids
        # Demo rows appear exactly once (no duplicate seeding after restart)
        assert ids.count("demo-rep-1") == 1
        assert ids.count("demo-rep-2") == 1
    finally:
        restarted_engine.dispose()


def test_nearby_radius_category_demo_and_expiry_filters():
    """Verify radius bounds, category filter, include_demo, include_expired, and distance sorting."""
    # Submit two reports at different distances and categories
    close = client.post(
        "/api/v1/reports",
        json={"category": "Road Obstruction", "latitude": 13.0827, "longitude": 80.2707},
    )
    far = client.post(
        "/api/v1/reports",
        json={"category": "Dark Road", "latitude": 13.0950, "longitude": 80.2707},  # ~1.37km north
    )
    old = client.post(
        "/api/v1/reports",
        json={
            "category": "Other",
            "latitude": 13.0828,
            "longitude": 80.2708,
            "reported_at": (datetime.now(timezone.utc) - timedelta(days=10)).isoformat(),
        },
    )
    assert close.status_code == 201
    assert far.status_code == 201
    assert old.status_code == 201

    # Invalid radius rejected (below 100 or above 25000)
    assert client.get("/api/v1/reports/nearby?lat=13.0827&lng=80.2707&radius_meters=50").status_code == 422
    assert client.get("/api/v1/reports/nearby?lat=13.0827&lng=80.2707&radius_meters=30000").status_code == 422

    # Tight radius excludes far report; default excludes expired
    tight = client.get("/api/v1/reports/nearby?lat=13.0827&lng=80.2707&radius_meters=500").json()
    assert [r["id"] for r in tight["reports"]] == [close.json()["id"]]

    # Category + wide radius
    cat_only = client.get(
        "/api/v1/reports/nearby?lat=13.0827&lng=80.2707&radius_meters=3000&category=Dark+Road"
    ).json()
    assert [r["id"] for r in cat_only["reports"]] == [far.json()["id"]]

    # include_expired=true surfaces old report
    with_expired = client.get(
        "/api/v1/reports/nearby?lat=13.0827&lng=80.2707&radius_meters=500&include_expired=true"
    ).json()
    assert old.json()["id"] in [r["id"] for r in with_expired["reports"]]

    # include_demo=false hides Bengaluru demo seeds
    no_demo = client.get(
        "/api/v1/reports/nearby?lat=12.9716&lng=77.5946&radius_meters=5000&include_demo=false"
    ).json()
    assert no_demo["has_demo_data"] is False
    assert all(not r["is_demo_data"] for r in no_demo["reports"])


def test_moderation_note_and_timestamp_persisted_without_api_drift(isolated_reports_db):
    """Verify moderation_note and moderated_at persist in DB without changing API response keys."""
    _, _, SessionLocal = isolated_reports_db
    created = client.post(
        "/api/v1/reports",
        json={"category": "Broken Streetlight", "latitude": 12.97, "longitude": 77.59},
    ).json()
    report_id = created["id"]

    patched = client.patch(
        f"/api/v1/reports/{report_id}/status",
        json={"status": "Reviewed", "moderation_note": "Verified by local volunteer."},
        headers={"X-Moderator-Token": settings.MODERATOR_KEY},
    )
    assert patched.status_code == 200
    body = patched.json()
    assert body["status"] == "Reviewed"
    # API contract preserved: internal moderation_note/moderated_at not leaked in response
    assert "moderation_note" not in body
    assert "moderated_at" not in body

    with SessionLocal() as db:
        row = db.scalar(select(CommunityReportModel).where(CommunityReportModel.id == report_id))
        assert row is not None
        assert row.status == "Reviewed"
        assert row.moderation_note == "Verified by local volunteer."
        assert row.moderated_at is not None


def test_postgis_spatial_queries_compile_for_postgresql_dialect():
    """Verify PostGIS Geography ST_DWithin and ST_Distance expressions compile cleanly for PostgreSQL."""
    now = datetime.now(timezone.utc)
    nearby_stmt = CommunityReportsService.build_postgis_nearby_stmt(
        latitude=12.9716,
        longitude=77.5946,
        radius_meters=2500.0,
        category="Dark Road",
        include_expired=False,
        include_demo=True,
        now=now,
    )
    nearby_sql = str(nearby_stmt.compile(dialect=postgresql.dialect()))
    assert "ST_DWithin" in nearby_sql
    assert "ST_Distance" in nearby_sql
    assert "ST_GeogFromText" in nearby_sql

    dup_stmt = CommunityReportsService.build_postgis_duplicate_stmt(
        category="Dark Road",
        latitude=12.9716,
        longitude=77.5946,
        reported_at=now,
        now=now,
    )
    dup_sql = str(dup_stmt.compile(dialect=postgresql.dialect()))
    assert "ST_DWithin" in dup_sql
    assert "ST_Distance" in dup_sql


@pytest.mark.anyio
async def test_nearby_help_points_parses_osm_and_handles_failures_honestly():
    """Verify genuine Overpass parsing, sorting by distance, unnamed fallback, and error honesty."""
    mock_osm_json = {
        "elements": [
            {
                "type": "node",
                "id": 101,
                "lat": 12.9750,
                "lon": 77.5980,
                "tags": {
                    "amenity": "hospital",
                    "name": "St. Martha's Hospital",
                    "addr:street": "Nrupathunga Road",
                    "addr:city": "Bengaluru",
                    "opening_hours": "24/7",
                },
            },
            {
                "type": "way",
                "id": 202,
                "center": {"lat": 12.9720, "lon": 77.5950},
                "tags": {
                    "amenity": "police",
                },
            },
        ]
    }

    async def handler_ok(request: httpx.Request) -> httpx.Response:
        return httpx.Response(200, json=mock_osm_json)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler_ok)) as mock_client:
        res = await HelpPointsService.fetch_nearby_help_points(
            latitude=12.9716,
            longitude=77.5946,
            radius_meters=3000,
            client=mock_client,
        )

    assert res.data_available is True
    assert res.total_count == 2
    # Sorted closest first (police station is closer)
    assert res.places[0].category == "Police Station"
    assert res.places[0].name == "Unnamed Police Station (OSM)"
    assert res.places[0].is_verified_open is False
    assert res.places[1].category == "Hospital"
    assert res.places[1].name == "St. Martha's Hospital"
    assert res.places[1].location_text == "Nrupathunga Road, Bengaluru"

    # Failure case must NEVER invent fake places
    async def handler_fail(request: httpx.Request) -> httpx.Response:
        return httpx.Response(503)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler_fail)) as fail_client:
        err_res = await HelpPointsService.fetch_nearby_help_points(
            latitude=12.9716,
            longitude=77.5946,
            client=fail_client,
        )

    assert err_res.data_available is False
    assert err_res.places == []
    assert err_res.total_count == 0
    assert err_res.error_message is not None


@pytest.mark.anyio
async def test_nearby_help_points_timeout_fallback_to_mirror_and_nominatim():
    """Verify fallback from timed-out Overpass primary to mirror and Nominatim without inventing places."""
    # 1. Primary Overpass times out -> mirror succeeds
    async def handler_mirror(request: httpx.Request) -> httpx.Response:
        if "overpass-api.de" in str(request.url):
            raise httpx.ReadTimeout("Primary timed out", request=request)
        if "maps.mail.ru" in str(request.url):
            return httpx.Response(
                200,
                json={
                    "elements": [
                        {
                            "type": "node",
                            "id": 55,
                            "lat": 37.3956,
                            "lon": -122.0816,
                            "tags": {"amenity": "police", "name": "Mountain View Police Department"},
                        }
                    ]
                },
            )
        return httpx.Response(503)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler_mirror)) as mirror_client:
        mirror_res = await HelpPointsService.fetch_nearby_help_points(
            latitude=37.4220,
            longitude=-122.0840,
            client=mirror_client,
        )

    assert mirror_res.data_available is True
    assert mirror_res.total_count == 1
    assert mirror_res.places[0].name == "Mountain View Police Department"

    # 2. All Overpass endpoints time out -> Nominatim OSM fallback succeeds
    async def handler_nominatim(request: httpx.Request) -> httpx.Response:
        url = str(request.url)
        if "overpass" in url:
            raise httpx.ReadTimeout("Overpass overloaded", request=request)
        if "nominatim.openstreetmap.org" in url:
            q = request.url.params.get("q")
            if q == "police":
                return httpx.Response(
                    200,
                    json=[
                        {
                            "osm_type": "way",
                            "osm_id": 77,
                            "lat": "37.3956",
                            "lon": "-122.0816",
                            "category": "amenity",
                            "type": "police",
                            "name": "Mountain View Police Department",
                            "address": {"road": "Villa Street", "city": "Mountain View"},
                        }
                    ],
                )
            return httpx.Response(
                200,
                json=[
                    {
                        "osm_type": "way",
                        "osm_id": 88,
                        "lat": "37.3682",
                        "lon": "-122.0798",
                        "category": "amenity",
                        "type": "hospital",
                        "name": "El Camino Hospital",
                        "address": {"road": "Grant Road", "city": "Mountain View"},
                    }
                ],
            )
        return httpx.Response(503)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler_nominatim)) as nom_client:
        nom_res = await HelpPointsService.fetch_nearby_help_points(
            latitude=37.4220,
            longitude=-122.0840,
            client=nom_client,
        )

    assert nom_res.data_available is True
    assert nom_res.total_count == 2
    assert {p.category for p in nom_res.places} == {"Police Station", "Hospital"}
    assert all(p.is_verified_open is False for p in nom_res.places)

    # 3. All Overpass & Nominatim time out -> honest failure with zero invented data
    async def handler_all_timeout(request: httpx.Request) -> httpx.Response:
        raise httpx.ReadTimeout("Network timeout", request=request)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler_all_timeout)) as timeout_client:
        fail_res = await HelpPointsService.fetch_nearby_help_points(
            latitude=37.4220,
            longitude=-122.0840,
            client=timeout_client,
        )

    assert fail_res.data_available is False
    assert fail_res.places == []
    assert "timed out" in (fail_res.error_message or "").lower()
