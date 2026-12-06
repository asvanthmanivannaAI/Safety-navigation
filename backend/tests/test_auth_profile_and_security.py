"""
Tests for Authentication, Profile, Contacts, Consent-Gated Route History,
Health DB Readiness, Rate Limiting, and SOS EmergencyEventRecord persistence.
"""
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker

from app.core.security import InMemoryRateLimiter
from app.db.base import Base
import app.models  # noqa: F401
from app.core.config import settings
from app.db.session import get_optional_db
from app.main import app
from app.services.sos_service import SosService
from app.services.user_service import UserService


def _sqlite_session_factory(tmp_path):
    db_file = tmp_path / "saferoute_auth_test.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False},
        future=True,
    )
    Base.metadata.create_all(bind=engine)
    return sessionmaker(bind=engine, autocommit=False, autoflush=False, expire_on_commit=False, class_=Session), engine


def test_health_includes_database_and_ai_readiness():
    client = TestClient(app)
    res = client.get("/api/v1/health/")
    assert res.status_code == 200
    data = res.json()
    assert data["status"] == "healthy"
    assert "database" in data
    assert "configured" in data["database"]
    assert "ai" in data
    assert "model" in data["ai"]


def test_auth_profile_contacts_and_consent_gated_history_with_sqlite(tmp_path, monkeypatch):
    from app.services.email_service import EmailDeliveryResult, EmailService

    captured_codes: list[str] = []

    def _fake_send_verification(*, to_email: str, full_name: str, code: str, expires_minutes: int = 30):
        captured_codes.append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    monkeypatch.setattr(EmailService, "send_verification_code", _fake_send_verification)

    SessionLocal, engine = _sqlite_session_factory(tmp_path)

    def _override_db():
        db = SessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_optional_db] = _override_db
    try:
        client = TestClient(app)

        # Register (unverified, no JWT issued yet)
        reg = client.post(
            "/api/v1/auth/register",
            json={
                "email": "Ananya@Example.com",
                "password": "StrongPassword123",
                "full_name": "Ananya Krishnan",
                "phone": "+919876543210",
                "preferred_language": "ta",
            },
        )
        assert reg.status_code == 201
        auth_data = reg.json()
        assert auth_data["access_token"] is None
        assert auth_data["verification_required"] is True
        assert auth_data["user"]["email"] == "ananya@example.com"
        assert auth_data["user"]["preferred_language"] == "ta"

        # Verify email -> issues JWT
        verify = client.post(
            "/api/v1/auth/verify-email",
            json={"email": "ananya@example.com", "code": captured_codes[-1]},
        )
        assert verify.status_code == 200
        token = verify.json()["access_token"]
        assert token

        # Duplicate email rejected
        dup = client.post(
            "/api/v1/auth/register",
            json={
                "email": "ananya@example.com",
                "password": "StrongPassword123",
                "full_name": "Duplicate",
            },
        )
        assert dup.status_code == 409

        # Wrong password rejected
        bad_login = client.post(
            "/api/v1/auth/login",
            json={"email": "ananya@example.com", "password": "wrong"},
        )
        assert bad_login.status_code == 401

        # Valid login
        good_login = client.post(
            "/api/v1/auth/login",
            json={"email": "ananya@example.com", "password": "StrongPassword123"},
        )
        assert good_login.status_code == 200
        headers = {"Authorization": f"Bearer {good_login.json()['access_token']}"}

        # Sync contacts
        contacts_res = client.put(
            "/api/v1/profile/contacts",
            headers=headers,
            json={
                "contacts": [
                    {"name": "Amma", "phone": "+919800000001", "relation": "Mother", "is_primary": True},
                    {"name": "Priya", "phone": "+919800000002", "relation": "Sister", "is_primary": False},
                ]
            },
        )
        assert contacts_res.status_code == 200
        assert len(contacts_res.json()) == 2

        # Route history disabled by default (privacy-first)
        hist_denied = client.post(
            "/api/v1/profile/route-history",
            headers=headers,
            json={
                "origin_label": "MG Road",
                "destination_label": "Indiranagar",
                "safety_score": 82,
                "risk_level": "Low Risk",
                "distance_meters": 1200,
                "duration_seconds": 900,
                "is_night_mode": False,
            },
        )
        assert hist_denied.status_code == 200
        assert hist_denied.json()["recorded"] is False

        # Enable route history consent and record
        pref_res = client.patch(
            "/api/v1/profile/preferences",
            headers=headers,
            json={"store_route_history_consent": True},
        )
        assert pref_res.status_code == 200
        assert pref_res.json()["store_route_history_consent"] is True

        hist_ok = client.post(
            "/api/v1/profile/route-history",
            headers=headers,
            json={
                "origin_label": "MG Road",
                "destination_label": "Indiranagar",
                "safety_score": 82,
                "risk_level": "Low Risk",
                "distance_meters": 1200,
                "duration_seconds": 900,
                "is_night_mode": True,
            },
        )
        assert hist_ok.status_code == 200
        assert hist_ok.json()["recorded"] is True

        # Full snapshot check
        snap = client.get("/api/v1/profile/me", headers=headers)
        assert snap.status_code == 200
        snap_data = snap.json()
        assert len(snap_data["contacts"]) == 2
        assert len(snap_data["route_history"]) == 1

        # Clear route history
        cleared = client.delete("/api/v1/profile/route-history", headers=headers)
        assert cleared.status_code == 200
        assert cleared.json()["deleted_count"] == 1
    finally:
        app.dependency_overrides.pop(get_optional_db, None)
        engine.dispose()


def test_auth_in_memory_fallback(monkeypatch):
    from app.services.email_service import EmailDeliveryResult, EmailService

    captured_codes: list[str] = []

    def _fake_send_verification(*, to_email: str, full_name: str, code: str, expires_minutes: int = 30):
        captured_codes.append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    monkeypatch.setattr(EmailService, "send_verification_code", _fake_send_verification)
    UserService.clear_in_memory()

    def _no_db():
        yield None

    app.dependency_overrides[get_optional_db] = _no_db
    try:
        client = TestClient(app)
        reg = client.post(
            "/api/v1/auth/register",
            json={
                "email": "guest_sync@example.com",
                "password": "Password1234",
                "full_name": "Guest Sync",
            },
        )
        assert reg.status_code == 201
        assert reg.json()["access_token"] is None
        verify = client.post(
            "/api/v1/auth/verify-email",
            json={"email": "guest_sync@example.com", "code": captured_codes[-1]},
        )
        assert verify.status_code == 200
        token = verify.json()["access_token"]
        me = client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {token}"})
        assert me.status_code == 200
        assert me.json()["email"] == "guest_sync@example.com"
    finally:
        app.dependency_overrides.pop(get_optional_db, None)


def test_sos_events_audit_persists_in_sqlite(tmp_path):
    SessionLocal, engine = _sqlite_session_factory(tmp_path)

    def _override_db():
        db = SessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_optional_db] = _override_db
    try:
        SosService._alerts.clear()
        client = TestClient(app)
        trig = client.post(
            "/api/v1/sos/trigger",
            json={
                "user_name": "Meera",
                "contacts": [{"id": "c1", "name": "Amma", "phone": "+919876543210"}],
                "include_location": True,
                "location": {"latitude": 12.9716, "longitude": 77.5946, "accuracy_meters": 10},
                "explicit_consent_confirmed": True,
            },
        )
        assert trig.status_code == 200
        alert_id = trig.json()["alert_id"]

        handoff = client.post(f"/api/v1/sos/{alert_id}/handoff", json={"channel": "device_sms"})
        assert handoff.status_code == 200

        unauth_events = client.get(f"/api/v1/sos/events?alert_id={alert_id}")
        assert unauth_events.status_code == 401

        prev_admin = settings.ADMIN_API_KEY
        settings.ADMIN_API_KEY = "test-strong-admin-key-123456"
        try:
            events = client.get(
                f"/api/v1/sos/events?alert_id={alert_id}",
                headers={"X-Admin-Token": settings.ADMIN_API_KEY},
            )
            assert events.status_code == 200
            event_types = [e["event_type"] for e in events.json()["events"]]
            assert "triggered" in event_types
            assert "sent" in event_types
        finally:
            settings.ADMIN_API_KEY = prev_admin
    finally:
        app.dependency_overrides.pop(get_optional_db, None)
        engine.dispose()


def test_rate_limiter_enforces_limit():
    limiter = InMemoryRateLimiter(max_requests_per_minute=3)
    assert limiter.check_and_record("127.0.0.1")[0] is True
    assert limiter.check_and_record("127.0.0.1")[0] is True
    assert limiter.check_and_record("127.0.0.1")[0] is True
    allowed, retry = limiter.check_and_record("127.0.0.1")
    assert allowed is False
    assert retry >= 1
