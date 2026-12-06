"""
Tests for Administrator Security, Access Control, Secret Validation,
and Append-Only Audit Logging (/api/v1/admin/logs & /api/v1/sos).
"""
from datetime import datetime, timedelta, timezone
import httpx
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.config import settings
from app.db.base import Base
from app.db.session import get_optional_db
from app.main import app
from app.services.admin_audit_service import AdminAuditService
from app.services.sos_service import SosService
from app.services.user_service import UserService

client = TestClient(app)


@pytest.fixture()
def sqlite_test_db(tmp_path, monkeypatch):
    db_file = tmp_path / "admin_audit.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False},
    )
    Base.metadata.create_all(bind=engine)
    SessionLocal = sessionmaker(
        bind=engine,
        autocommit=False,
        autoflush=False,
        expire_on_commit=False,
    )

    AdminAuditService.clear_in_memory()
    UserService.clear_in_memory()
    SosService.clear_alerts()

    monkeypatch.setattr(
        settings,
        "ADMIN_API_KEY",
        "admin-strong-test-secret-key-987654",
    )

    def _override_db():
        db = SessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_optional_db] = _override_db
    try:
        yield SessionLocal, engine
    finally:
        app.dependency_overrides.pop(get_optional_db, None)
        AdminAuditService.clear_in_memory()
        UserService.clear_in_memory()
        SosService.clear_alerts()
        engine.dispose()


def test_admin_logs_reject_anonymous_ordinary_users_and_moderators(sqlite_test_db, monkeypatch):
    # Register an ordinary user
    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "ordinary@example.com",
            "password": "StrongPassword123",
            "full_name": "Ordinary User",
        },
    )
    assert reg.status_code == 201
    user_jwt = reg.json()["access_token"]

    # 1. Anonymous caller -> 403
    assert client.get("/api/v1/admin/logs").status_code == 403

    # 2. Ordinary authenticated user JWT -> 403
    assert (
        client.get(
            "/api/v1/admin/logs",
            headers={"Authorization": f"Bearer {user_jwt}"},
        ).status_code
        == 403
    )

    # 3. Moderator token cannot access admin logs -> 403
    assert (
        client.get(
            "/api/v1/admin/logs",
            headers={"X-Moderator-Token": settings.MODERATOR_KEY},
        ).status_code
        == 403
    )

    # 4. Weak/unconfigured admin secret -> 503
    monkeypatch.setattr(settings, "ADMIN_API_KEY", "short")
    assert (
        client.get(
            "/api/v1/admin/logs",
            headers={"X-Admin-Token": "short"},
        ).status_code
        == 503
    )


def test_admin_logs_record_events_without_secrets_and_support_filters(sqlite_test_db, monkeypatch):
    from app.services.email_service import EmailDeliveryResult, EmailService

    captured_codes: list[str] = []

    def _fake_send_verification(*, to_email: str, full_name: str, code: str, expires_minutes: int = 30):
        captured_codes.append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    monkeypatch.setattr(EmailService, "send_verification_code", _fake_send_verification)

    # 1. Registration & email verification & failed login & successful login
    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "meera@example.com",
            "password": "UniqueUserPass999",
            "full_name": "Meera Nair",
        },
    )
    assert reg.status_code == 201
    assert reg.json()["access_token"] is None
    assert reg.json()["verification_required"] is True

    verified = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "meera@example.com", "code": captured_codes[-1]},
    )
    assert verified.status_code == 200
    token = verified.json()["access_token"]

    bad_login = client.post(
        "/api/v1/auth/login",
        json={"email": "meera@example.com", "password": "WrongPassword!"},
    )
    assert bad_login.status_code == 401

    ok_login = client.post(
        "/api/v1/auth/login",
        json={"email": "meera@example.com", "password": "UniqueUserPass999"},
    )
    assert ok_login.status_code == 200

    # 2. Contact sync (never log phone numbers)
    sync_resp = client.put(
        "/api/v1/profile/contacts",
        headers={"Authorization": f"Bearer {token}"},
        json={
            "contacts": [
                {
                    "name": "Amma",
                    "phone": "+919876543210",
                    "relation": "Parent",
                    "is_primary": True,
                }
            ]
        },
    )
    assert sync_resp.status_code == 200

    # 3. SOS lifecycle + ownership enforcement
    trig = client.post(
        "/api/v1/sos/trigger",
        headers={"Authorization": f"Bearer {token}"},
        json={
            "user_name": "Meera Nair",
            "contacts": [{"id": "c1", "name": "Amma", "phone": "+919876543210"}],
            "include_location": False,
            "explicit_consent_confirmed": True,
        },
    )
    assert trig.status_code == 200
    alert_id = trig.json()["alert_id"]

    # Another user cannot read Meera's SOS alert or events
    other = client.post(
        "/api/v1/auth/register",
        json={
            "email": "other@example.com",
            "password": "OtherUserPass999",
            "full_name": "Other User",
        },
    )
    assert other.status_code == 201
    other_verified = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "other@example.com", "code": captured_codes[-1]},
    )
    assert other_verified.status_code == 200
    other_token = other_verified.json()["access_token"]
    assert (
        client.get(
            f"/api/v1/sos/{alert_id}",
            headers={"Authorization": f"Bearer {other_token}"},
        ).status_code
        == 403
    )
    assert (
        client.get(
            f"/api/v1/sos/events?alert_id={alert_id}",
            headers={"Authorization": f"Bearer {other_token}"},
        ).status_code
        == 403
    )
    # Owner can read her own SOS alert and events
    assert (
        client.get(
            f"/api/v1/sos/{alert_id}",
            headers={"Authorization": f"Bearer {token}"},
        ).status_code
        == 200
    )
    assert (
        client.get(
            f"/api/v1/sos/events?alert_id={alert_id}",
            headers={"Authorization": f"Bearer {token}"},
        ).status_code
        == 200
    )

    # 4. AI provider failure logged without key leak
    monkeypatch.setattr(settings, "AI_API_KEY", "AIzaSySecretKeyShouldNeverAppear")

    async def mock_post_timeout(*args, **kwargs):
        raise httpx.ReadTimeout("timeout")

    monkeypatch.setattr(httpx.AsyncClient, "post", mock_post_timeout)
    chat_resp = client.post(
        "/api/v1/assistant/chat",
        json={"message": "Give safety tips"},
    )
    assert chat_resp.status_code == 200

    # 5. Admin queries logs with pagination & category filters
    admin_resp = client.get(
        "/api/v1/admin/logs?page=1&page_size=50",
        headers={
            "X-Admin-Token": settings.ADMIN_API_KEY,
            "X-Admin-Actor": "sec_lead",
        },
    )
    assert admin_resp.status_code == 200
    body = admin_resp.json()
    assert body["total"] >= 6
    categories = {item["category"] for item in body["items"]}
    assert {"auth", "auth_failure", "contacts_sync", "sos_lifecycle", "ai_provider_error", "admin_action"}.issubset(
        categories
    )

    # Actor identity recorded for admin query
    admin_actions = [i for i in body["items"] if i["category"] == "admin_action"]
    assert admin_actions[0]["actor_id"] == "admin:sec_lead"

    # Secrets & personal phone numbers must NEVER appear in serialized audit logs
    serialized = str(body)
    assert "UniqueUserPass999" not in serialized
    assert "WrongPassword!" not in serialized
    assert "AIzaSySecretKeyShouldNeverAppear" not in serialized
    assert token not in serialized
    assert settings.ADMIN_API_KEY not in serialized
    assert "+919876543210" not in serialized

    # Category & date filtering
    filtered = client.get(
        "/api/v1/admin/logs?category=contacts_sync&page=1&page_size=5",
        headers={"X-Admin-Token": settings.ADMIN_API_KEY},
    )
    assert filtered.status_code == 200
    assert all(i["category"] == "contacts_sync" for i in filtered.json()["items"])

    future = (datetime.now(timezone.utc) + timedelta(days=1)).isoformat()
    empty_date = client.get(
        "/api/v1/admin/logs",
        params={"start_date": future},
        headers={"X-Admin-Token": settings.ADMIN_API_KEY},
    )
    assert empty_date.status_code == 200
    assert empty_date.json()["total"] == 0


def test_production_secret_validation_rejects_defaults(monkeypatch):
    monkeypatch.setattr(settings, "ENVIRONMENT", "production")
    monkeypatch.setattr(settings, "AUTH_SECRET_KEY", "saferoute-dev-jwt-secret-change-in-prod")
    with pytest.raises(RuntimeError, match="SAFEROUTE_AUTH_SECRET_KEY"):
        settings.validate_production_secrets()

    monkeypatch.setattr(settings, "AUTH_SECRET_KEY", "prod-jwt-secret-strong-value-123456")
    monkeypatch.setattr(settings, "MODERATOR_KEY", "saferoute-mod-demo")
    with pytest.raises(RuntimeError, match="SAFEROUTE_MODERATOR_KEY"):
        settings.validate_production_secrets()

    monkeypatch.setattr(settings, "MODERATOR_KEY", "prod-mod-secret-strong-value-123456")
    monkeypatch.setattr(settings, "ADMIN_API_KEY", "")
    with pytest.raises(RuntimeError, match="SAFEROUTE_ADMIN_KEY"):
        settings.validate_production_secrets()

    monkeypatch.setattr(settings, "ADMIN_API_KEY", "prod-admin-secret-strong-value-123456")
    monkeypatch.setattr(settings, "EMAIL_PROVIDER", "disabled")
    with pytest.raises(RuntimeError, match="SAFEROUTE_EMAIL_PROVIDER"):
        settings.validate_production_secrets()

    monkeypatch.setattr(settings, "EMAIL_PROVIDER", "brevo")
    monkeypatch.setattr(settings, "EMAIL_API_KEY", "")
    with pytest.raises(RuntimeError, match="SAFEROUTE_EMAIL_API_KEY"):
        settings.validate_production_secrets()

    monkeypatch.setattr(settings, "EMAIL_API_KEY", "xkeysib-prod-key-123456")
    monkeypatch.setattr(settings, "EMAIL_FROM", "invalid-email")
    with pytest.raises(RuntimeError, match="SAFEROUTE_EMAIL_FROM"):
        settings.validate_production_secrets()

    monkeypatch.setattr(settings, "EMAIL_FROM", "noreply@saferoute.app")
    settings.validate_production_secrets()


def test_app_startup_validates_production_secrets_only_in_production(monkeypatch):
    # Non-production startup succeeds even with dev/empty secrets
    monkeypatch.setattr(settings, "ENVIRONMENT", "development")
    monkeypatch.setattr(settings, "ADMIN_API_KEY", "")
    monkeypatch.setattr(settings, "EMAIL_PROVIDER", "disabled")
    with TestClient(app) as c:
        assert c.get("/api/v1/health/").status_code == 200

    # Production startup fails fast when a secret is weak/default, without leaking values
    monkeypatch.setattr(settings, "ENVIRONMENT", "production")
    monkeypatch.setattr(settings, "AUTH_SECRET_KEY", "prod-jwt-secret-strong-value-123456")
    monkeypatch.setattr(settings, "MODERATOR_KEY", "prod-mod-secret-strong-value-123456")
    monkeypatch.setattr(settings, "ADMIN_API_KEY", "weak-secret")
    with pytest.raises(RuntimeError) as exc_info:
        with TestClient(app):
            pass
    assert "SAFEROUTE_ADMIN_KEY" in str(exc_info.value)
    assert "weak-secret" not in str(exc_info.value)

    # Production startup succeeds when all secrets and Brevo config are strong
    monkeypatch.setattr(settings, "ADMIN_API_KEY", "prod-admin-secret-strong-value-123456")
    monkeypatch.setattr(settings, "EMAIL_PROVIDER", "brevo")
    monkeypatch.setattr(settings, "EMAIL_API_KEY", "xkeysib-prod-key-123456")
    monkeypatch.setattr(settings, "EMAIL_FROM", "noreply@saferoute.app")
    with TestClient(app) as c:
        assert c.get("/api/v1/health/").status_code == 200
