"""
Backend Unit and Integration Tests for Stage 8 – Emergency SOS.
"""
import pytest
from fastapi.testclient import TestClient

from app.main import app
from app.services.sos_service import SosService

client = TestClient(app)


@pytest.fixture(autouse=True)
def reset_sos_alerts():
    SosService.clear_alerts()
    yield
    SosService.clear_alerts()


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
