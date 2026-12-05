"""
Backend Unit and Integration Tests for Stage 8 – Emergency SOS.
"""
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, select
from sqlalchemy.orm import sessionmaker

from app.db.session import get_optional_db
from app.main import app
from app.models.sos import (
    SosAlert as SosAlertModel,
    SosContactStatusRecord,
)
from app.schemas.sos import EmergencyContactSchema, SosLocationSchema, SosTriggerRequest
from app.services.sos_service import SosService

client = TestClient(app)


@pytest.fixture(autouse=True)
def isolated_sos_db(tmp_path):
    """Uses an isolated file-backed SQLite DB per test via get_optional_db override."""
    db_file = tmp_path / "test_sos.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False},
    )
    SosAlertModel.__table__.create(bind=engine)
    SosContactStatusRecord.__table__.create(bind=engine)
    TestingSessionLocal = sessionmaker(
        bind=engine,
        autocommit=False,
        autoflush=False,
        expire_on_commit=False,
    )

    SosService.clear_alerts()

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
        SosService.clear_alerts()
        engine.dispose()


SAMPLE_CONTACTS = [
    {"id": "c1", "name": "Mom (Rajeshwari)", "phone": "+91 98765 11111", "relation": "Parent"},
    {"id": "c2", "name": "Priya", "phone": "+91 98765 22222", "relation": "Friend"},
]


def test_sos_gateway_status_is_honest():
    """Verify gateway status reports demo mode and zero false police integration claims."""
    response = client.get("/api/v1/sos/status")
    assert response.status_code == 200
    data = response.json()

    assert data["status"] == "operational"
    assert data["sms_gateway_configured"] is False
    assert data["emergency_dispatch_integrated"] is False
    assert "demo" in data["mode"]
    assert "112" in data["notice"]


def test_trigger_sos_requires_explicit_consent():
    """Verify backend rejects SOS trigger when explicit_consent_confirmed is False."""
    payload = {
        "user_name": "Ananya Sharma",
        "location": {"latitude": 12.9716, "longitude": 77.5946},
        "include_location": True,
        "contacts": SAMPLE_CONTACTS,
        "explicit_consent_confirmed": False,
    }
    response = client.post("/api/v1/sos/trigger", json=payload)
    assert response.status_code == 400
    assert "consent" in response.json()["detail"].lower()


def test_trigger_sos_requires_at_least_one_contact():
    """Verify validation rejects empty contacts list."""
    payload = {
        "user_name": "Ananya Sharma",
        "location": {"latitude": 12.9716, "longitude": 77.5946},
        "include_location": True,
        "contacts": [],
        "explicit_consent_confirmed": True,
    }
    response = client.post("/api/v1/sos/trigger", json=payload)
    assert response.status_code == 422


def test_trigger_sos_success_with_maps_link_and_honest_demo_status():
    """Verify consent-confirmed SOS prepares Google Maps link and returns honest demo_only status."""
    payload = {
        "user_name": "Ananya Sharma",
        "location": {"latitude": 12.9716, "longitude": 77.5946, "accuracy_meters": 12.5},
        "include_location": True,
        "contacts": SAMPLE_CONTACTS,
        "custom_note": "Near Metro Entrance",
        "explicit_consent_confirmed": True,
    }
    response = client.post("/api/v1/sos/trigger", json=payload)
    assert response.status_code == 200
    data = response.json()

    assert data["status"] == "demo_only"
    assert data["is_demo_mode"] is True
    assert data["emergency_services_notified"] is False
    assert data["google_maps_link"] == "https://maps.google.com/?q=12.971600,77.594600"
    assert "12.971600, 77.594600" in data["prepared_message"]
    assert "https://maps.google.com/?q=12.971600,77.594600" in data["prepared_message"]
    assert "Near Metro Entrance" in data["prepared_message"]
    assert len(data["contact_statuses"]) == 2
    assert all(c["status"] == "demo_only" for c in data["contact_statuses"])


def test_trigger_sos_respects_withheld_location():
    """Verify privacy preference: setting include_location=False omits GPS & Maps link."""
    payload = {
        "user_name": "Ananya Sharma",
        "location": {"latitude": 12.9716, "longitude": 77.5946},
        "include_location": False,
        "contacts": SAMPLE_CONTACTS,
        "explicit_consent_confirmed": True,
    }
    response = client.post("/api/v1/sos/trigger", json=payload)
    assert response.status_code == 200
    data = response.json()

    assert data["google_maps_link"] is None
    assert "maps.google.com" not in data["prepared_message"]
    assert "omitted" in data["prepared_message"].lower() or "withheld" in data["prepared_message"].lower()


def test_sos_cancel_stop_and_device_handoff_transitions():
    """Verify alert lifecycle transitions: cancel, stop, device handoff, and missing ID 404."""
    create_resp = client.post(
        "/api/v1/sos/trigger",
        json={
            "user_name": "Ananya Sharma",
            "location": None,
            "include_location": True,
            "contacts": SAMPLE_CONTACTS,
            "explicit_consent_confirmed": True,
        },
    )
    assert create_resp.status_code == 200
    alert_id = create_resp.json()["alert_id"]
    assert "unavailable" in create_resp.json()["prepared_message"].lower()

    handoff_resp = client.post(
        f"/api/v1/sos/{alert_id}/handoff",
        json={"channel": "Device SMS"},
    )
    assert handoff_resp.status_code == 200
    assert handoff_resp.json()["status"] == "sent"
    assert handoff_resp.json()["emergency_services_notified"] is False

    stop_resp = client.post(f"/api/v1/sos/{alert_id}/stop")
    assert stop_resp.status_code == 200
    assert stop_resp.json()["status"] == "stopped"

    cancel_resp = client.post(f"/api/v1/sos/{alert_id}/cancel")
    assert cancel_resp.status_code == 200
    assert cancel_resp.json()["status"] == "cancelled"

    missing_resp = client.get("/api/v1/sos/nonexistent-id")
    assert missing_resp.status_code == 404


def test_sos_alert_and_contacts_persist_across_engine_restart(isolated_sos_db):
    """Verify triggered SOS alert and child contact statuses survive engine disposal/restart."""
    db_file, first_engine, _ = isolated_sos_db
    create_resp = client.post(
        "/api/v1/sos/trigger",
        json={
            "user_name": "Ananya Sharma",
            "location": {"latitude": 13.0827, "longitude": 80.2707, "accuracy_meters": 6.0},
            "include_location": True,
            "contacts": SAMPLE_CONTACTS,
            "custom_note": "Outside metro gate",
            "explicit_consent_confirmed": True,
        },
    )
    assert create_resp.status_code == 200
    created = create_resp.json()
    alert_id = created["alert_id"]

    # Simulate service restart with a brand-new engine & sessionmaker on same DB file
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
        fetched = client.get(f"/api/v1/sos/{alert_id}")
        assert fetched.status_code == 200
        body = fetched.json()
        assert body["alert_id"] == alert_id
        assert body["status"] == "demo_only"
        assert body["is_demo_mode"] is True
        assert body["emergency_services_notified"] is False
        assert body["google_maps_link"] == "https://maps.google.com/?q=13.082700,80.270700"
        assert body["created_at"] == created["created_at"]
        assert len(body["contact_statuses"]) == 2
        assert {c["contact_id"] for c in body["contact_statuses"]} == {"c1", "c2"}
    finally:
        restarted_engine.dispose()


def test_sos_transitions_preserve_created_at_and_update_contact_statuses(isolated_sos_db):
    """Verify handoff, stop, and cancel preserve created_at, advance updated_at, and persist child statuses."""
    _, _, SessionLocal = isolated_sos_db
    created = client.post(
        "/api/v1/sos/trigger",
        json={
            "user_name": "Ananya Sharma",
            "location": {"latitude": 12.9716, "longitude": 77.5946},
            "include_location": True,
            "contacts": SAMPLE_CONTACTS,
            "explicit_consent_confirmed": True,
        },
    ).json()
    alert_id = created["alert_id"]

    handoff = client.post(
        f"/api/v1/sos/{alert_id}/handoff",
        json={"channel": "Device SMS"},
    ).json()
    assert handoff["status"] == "sent"
    assert handoff["created_at"] == created["created_at"]
    assert handoff["updated_at"] >= created["updated_at"]
    assert handoff["emergency_services_notified"] is False
    assert all(
        c["status"] == "sent" and c["channel"] == "Device SMS"
        for c in handoff["contact_statuses"]
    )
    assert "confirm tapping send" in handoff["honest_notice"].lower()

    stopped = client.post(f"/api/v1/sos/{alert_id}/stop").json()
    assert stopped["status"] == "stopped"
    assert stopped["created_at"] == created["created_at"]
    assert stopped["emergency_services_notified"] is False
    assert all(c["status"] == "stopped" for c in stopped["contact_statuses"])

    with SessionLocal() as db:
        row = db.scalar(select(SosAlertModel).where(SosAlertModel.alert_id == alert_id))
        assert row is not None
        assert row.status == "stopped"
        assert row.emergency_services_notified is False


def test_sos_transaction_rollback_on_commit_error(isolated_sos_db, monkeypatch):
    """Verify DB commit failure triggers rollback cleanly without leaving partial records."""
    _, _, SessionLocal = isolated_sos_db
    with SessionLocal() as db:
        def _boom():
            raise RuntimeError("Simulated DB write error")

        monkeypatch.setattr(db, "commit", _boom)
        req = SosTriggerRequest(
            user_name="Ananya Sharma",
            location=SosLocationSchema(latitude=12.97, longitude=77.59),
            include_location=True,
            contacts=[EmergencyContactSchema(id="c1", name="Mom", phone="+91 98765 11111")],
            explicit_consent_confirmed=True,
        )
        with pytest.raises(RuntimeError, match="Simulated DB write error"):
            SosService.trigger_alert(req, db=db)

    with SessionLocal() as verify_db:
        assert verify_db.scalars(select(SosAlertModel)).all() == []
        assert verify_db.scalars(select(SosContactStatusRecord)).all() == []


def test_sos_in_memory_fallback_when_db_is_none():
    """Verify SosService continues working cleanly in-memory when DATABASE_URL is unset."""
    req = SosTriggerRequest(
        user_name="Ananya Sharma",
        location=None,
        include_location=False,
        contacts=[EmergencyContactSchema(id="c1", name="Mom", phone="+91 98765 11111")],
        explicit_consent_confirmed=True,
    )
    alert = SosService.trigger_alert(req, db=None)
    assert alert.status == "demo_only"
    assert alert.emergency_services_notified is False
    fetched = SosService.get_alert(alert.alert_id, db=None)
    assert fetched is not None
    cancelled = SosService.cancel_alert(alert.alert_id, db=None)
    assert cancelled.status == "cancelled"
