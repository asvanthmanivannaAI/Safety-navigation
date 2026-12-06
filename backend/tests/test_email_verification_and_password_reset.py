"""
Tests for email verification, resend cooldown, forgot/reset password,
Brevo email service delivery/failure/disabled handling, and existing verified migration.
"""
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Optional

from alembic import command
from alembic.config import Config
from fastapi.testclient import TestClient
import httpx
import pytest
from sqlalchemy import create_engine, select
from sqlalchemy.orm import sessionmaker

from app.core.config import settings
from app.core.security import hash_password
from app.db.base import Base
from app.db.session import get_optional_db
from app.main import app
from app.models.user_data import AuthActionTokenRecord, User
from app.services.email_service import EmailDeliveryResult, EmailService
from app.services.user_service import UserService


@pytest.fixture
def sqlite_auth_db(tmp_path, monkeypatch):
    db_file = tmp_path / "auth_recovery.db"
    engine = create_engine(
        f"sqlite:///{db_file}",
        connect_args={"check_same_thread": False},
    )
    Base.metadata.create_all(bind=engine)
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

    def _override_db():
        db = SessionLocal()
        try:
            yield db
        finally:
            db.close()

    monkeypatch.setattr("app.services.user_service.SessionLocal", SessionLocal)
    UserService.clear_in_memory()
    app.dependency_overrides[get_optional_db] = _override_db
    try:
        yield SessionLocal
    finally:
        app.dependency_overrides.clear()
        from app.api.v1.endpoints.auth import _auth_action_limiter
        from app.main import _rate_limiter

        _rate_limiter._buckets.clear()
        _auth_action_limiter._buckets.clear()
        Base.metadata.drop_all(bind=engine)
        engine.dispose()


def _capture_codes(monkeypatch) -> dict[str, list[str]]:
    captured: dict[str, list[str]] = {"verify": [], "reset": []}

    def _send_verify(*, to_email: str, full_name: str, code: str, expires_minutes: int = 30):
        captured["verify"].append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    def _send_reset(*, to_email: str, full_name: str, code: str, expires_minutes: int = 15):
        captured["reset"].append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    monkeypatch.setattr(EmailService, "send_verification_code", _send_verify)
    monkeypatch.setattr(EmailService, "send_password_reset_code", _send_reset)
    return captured


def test_registration_requires_verification_and_blocks_unverified_login(sqlite_auth_db, monkeypatch):
    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "kavya@example.com",
            "password": "StrongPassword123!",
            "full_name": "Kavya Rao",
        },
    )
    assert reg.status_code == 201
    body = reg.json()
    assert body["access_token"] is None
    assert body["verification_required"] is True
    assert body["email_sent"] is True
    assert body["user"]["email_verified"] is False
    assert len(captured["verify"]) == 1

    # Token hash is stored, never plaintext code
    with sqlite_auth_db() as db:
        token_row = db.scalar(select(AuthActionTokenRecord))
        assert token_row is not None
        assert token_row.token_hash != captured["verify"][0]
        assert captured["verify"][0] not in token_row.token_hash

    # Unverified login rejected with 403
    login_unverified = client.post(
        "/api/v1/auth/login",
        json={"email": "kavya@example.com", "password": "StrongPassword123!"},
    )
    assert login_unverified.status_code == 403
    assert "verify" in login_unverified.json()["detail"].lower()

    # Email verification succeeds and returns active JWT
    verified = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "kavya@example.com", "code": captured["verify"][0]},
    )
    assert verified.status_code == 200
    vbody = verified.json()
    assert vbody["access_token"]
    assert vbody["verification_required"] is False
    assert vbody["user"]["email_verified"] is True

    # Subsequent login succeeds
    login_ok = client.post(
        "/api/v1/auth/login",
        json={"email": "kavya@example.com", "password": "StrongPassword123!"},
    )
    assert login_ok.status_code == 200
    assert login_ok.json()["access_token"]


def test_expired_verification_code_fails(sqlite_auth_db, monkeypatch):
    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "expired@example.com",
            "password": "StrongPassword123!",
            "full_name": "Expired User",
        },
    )
    assert reg.status_code == 201

    with sqlite_auth_db() as db:
        row = db.scalar(select(AuthActionTokenRecord))
        row.expires_at = datetime.now(timezone.utc) - timedelta(minutes=1)
        db.commit()

    resp = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "expired@example.com", "code": captured["verify"][0]},
    )
    assert resp.status_code == 400
    assert "expired" in resp.json()["detail"].lower()


def test_max_verification_attempts_locks_out_code(sqlite_auth_db, monkeypatch):
    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "lockout@example.com",
            "password": "StrongPassword123!",
            "full_name": "Lockout User",
        },
    )
    assert reg.status_code == 201
    real_code = captured["verify"][0]
    wrong_code = "000000" if real_code != "000000" else "999999"

    for _ in range(5):
        bad = client.post(
            "/api/v1/auth/verify-email",
            json={"email": "lockout@example.com", "code": wrong_code},
        )
        assert bad.status_code == 400

    # Even the real code is now rejected because max attempts (5) was reached
    locked = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "lockout@example.com", "code": real_code},
    )
    assert locked.status_code == 400
    assert "too many" in locked.json()["detail"].lower()


def test_resend_verification_cooldown_and_prior_code_invalidation(sqlite_auth_db, monkeypatch):
    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "resend@example.com",
            "password": "StrongPassword123!",
            "full_name": "Resend User",
        },
    )
    assert reg.status_code == 201
    first_code = captured["verify"][0]

    # Immediate resend is suppressed internally without leaking 429 or account state
    too_soon = client.post(
        "/api/v1/auth/resend-verification",
        json={"email": "resend@example.com"},
    )
    nonexistent = client.post(
        "/api/v1/auth/resend-verification",
        json={"email": "doesnotexist@example.com"},
    )
    assert too_soon.status_code == 200
    assert nonexistent.status_code == 200
    assert too_soon.json() == nonexistent.json()
    assert "email_sent" not in too_soon.json()
    assert len(captured["verify"]) == 1

    # Move creation timestamp back 61 seconds
    with sqlite_auth_db() as db:
        row = db.scalar(select(AuthActionTokenRecord))
        row.created_at = datetime.now(timezone.utc) - timedelta(seconds=61)
        db.commit()

    resent = client.post(
        "/api/v1/auth/resend-verification",
        json={"email": "resend@example.com"},
    )
    assert resent.status_code == 200
    assert resent.json() == nonexistent.json()
    assert len(captured["verify"]) == 2
    second_code = captured["verify"][1]

    # Old code must no longer work
    old_attempt = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "resend@example.com", "code": first_code},
    )
    assert old_attempt.status_code == 400

    # New code succeeds
    new_attempt = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "resend@example.com", "code": second_code},
    )
    assert new_attempt.status_code == 200
    assert new_attempt.json()["access_token"]


def test_forgot_password_anti_enumeration_and_reset_invalidates_sessions(sqlite_auth_db, monkeypatch):
    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    # Unknown email returns generic 200 without leaking existence or email_sent
    unknown = client.post(
        "/api/v1/auth/forgot-password",
        json={"email": "nobody@example.com"},
    )
    assert unknown.status_code == 200
    assert "if an account exists" in unknown.json()["message"].lower()
    assert "email_sent" not in unknown.json()
    assert len(captured["reset"]) == 0

    # Register & verify real user
    client.post(
        "/api/v1/auth/register",
        json={
            "email": "priya@example.com",
            "password": "OldPassword123!",
            "full_name": "Priya Nair",
        },
    )
    verify = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "priya@example.com", "code": captured["verify"][0]},
    )
    old_token = verify.json()["access_token"]
    assert client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {old_token}"}).status_code == 200

    # Forgot password for existing user returns identical response body
    forgot = client.post(
        "/api/v1/auth/forgot-password",
        json={"email": "priya@example.com"},
    )
    assert forgot.status_code == 200
    assert forgot.json() == unknown.json()
    assert len(captured["reset"]) == 1

    # Immediate second forgot-password within 60s is suppressed internally with identical response
    forgot_again = client.post(
        "/api/v1/auth/forgot-password",
        json={"email": "priya@example.com"},
    )
    assert forgot_again.status_code == 200
    assert forgot_again.json() == unknown.json()
    assert len(captured["reset"]) == 1

    # Reset password
    reset = client.post(
        "/api/v1/auth/reset-password",
        json={
            "email": "priya@example.com",
            "code": captured["reset"][0],
            "new_password": "NewPassword456!",
        },
    )
    assert reset.status_code == 200

    # Existing JWT from before password reset is invalidated
    me_after_reset = client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {old_token}"},
    )
    assert me_after_reset.status_code == 401

    # Old password fails, new password succeeds
    assert client.post(
        "/api/v1/auth/login",
        json={"email": "priya@example.com", "password": "OldPassword123!"},
    ).status_code == 401
    new_login = client.post(
        "/api/v1/auth/login",
        json={"email": "priya@example.com", "password": "NewPassword456!"},
    )
    assert new_login.status_code == 200
    assert new_login.json()["access_token"]


def test_brevo_email_service_delivery_failure_and_disabled_modes(monkeypatch):
    # 1. Disabled mode never calls HTTP and returns sent=False
    monkeypatch.setattr(settings, "EMAIL_PROVIDER", "disabled")
    monkeypatch.setattr(settings, "EMAIL_API_KEY", "")
    monkeypatch.setattr(settings, "EMAIL_FROM", "")
    disabled_res = EmailService.send_verification_code(
        to_email="user@example.com",
        full_name="Test User",
        code="123456",
    )
    assert disabled_res.sent is False
    assert disabled_res.provider == "disabled"

    # 2. Brevo configured + HTTP 201 -> sent=True
    monkeypatch.setattr(settings, "EMAIL_PROVIDER", "brevo")
    monkeypatch.setattr(settings, "EMAIL_API_KEY", "xkeysib-test-fake-key-123456")
    monkeypatch.setattr(settings, "EMAIL_FROM", "noreply@saferoute.app")

    recorded_calls: list[dict] = []

    def _mock_post_ok(self, url, *, json=None, headers=None):
        recorded_calls.append({"url": url, "json": json, "headers": headers})
        return httpx.Response(201, json={"messageId": "<msg-123>"})

    monkeypatch.setattr(httpx.Client, "post", _mock_post_ok)
    ok_res = EmailService.send_verification_code(
        to_email="user@example.com",
        full_name="Test User",
        code="654321",
    )
    assert ok_res.sent is True
    assert ok_res.provider == "brevo"
    assert recorded_calls[0]["headers"]["api-key"] == "xkeysib-test-fake-key-123456"
    assert "654321" in recorded_calls[0]["json"]["textContent"]

    # 3. Brevo HTTP 500 -> sent=False (never pretends delivery succeeded)
    def _mock_post_fail(self, url, *, json=None, headers=None):
        return httpx.Response(500, json={"message": "upstream error"})

    monkeypatch.setattr(httpx.Client, "post", _mock_post_fail)
    fail_res = EmailService.send_password_reset_code(
        to_email="user@example.com",
        full_name="Test User",
        code="111222",
    )
    assert fail_res.sent is False
    assert fail_res.error_code == "http_500"


def test_existing_migrated_accounts_remain_verified(tmp_path, monkeypatch):
    db_file = tmp_path / "migrated.db"
    monkeypatch.setattr(settings, "DATABASE_URL", f"sqlite:///{db_file}")
    backend_dir = Path(__file__).resolve().parents[1]
    alembic_cfg = Config(str(backend_dir / "alembic.ini"))
    alembic_cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    alembic_cfg.set_main_option("sqlalchemy.url", f"sqlite:///{db_file}")

    # Upgrade to 20261206_0002 (before email verification columns existed)
    command.upgrade(alembic_cfg, "20261206_0002")

    engine = create_engine(f"sqlite:///{db_file}", connect_args={"check_same_thread": False})
    now = datetime.now(timezone.utc)
    pw_hash = hash_password("ExistingUserPass123!")
    with engine.begin() as conn:
        conn.exec_driver_sql(
            """
            INSERT INTO users (id, email, password_hash, full_name, phone, is_active, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            ("usr_existing_1", "legacy@example.com", pw_hash, "Legacy User", None, 1, now, now),
        )
    engine.dispose()

    # Upgrade to head (20261206_0003)
    command.upgrade(alembic_cfg, "head")

    engine = create_engine(f"sqlite:///{db_file}", connect_args={"check_same_thread": False})
    SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

    def _override_db():
        db = SessionLocal()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_optional_db] = _override_db
    try:
        client = TestClient(app)
        login_resp = client.post(
            "/api/v1/auth/login",
            json={"email": "legacy@example.com", "password": "ExistingUserPass123!"},
        )
        assert login_resp.status_code == 200
        assert login_resp.json()["user"]["email_verified"] is True
        assert login_resp.json()["access_token"]
    finally:
        app.dependency_overrides.clear()
        engine.dispose()


def test_failed_email_delivery_permits_immediate_retry(sqlite_auth_db, monkeypatch):
    captured: list[str] = []
    should_fail = {"value": True}

    def _flaky_send_verify(*, to_email: str, full_name: str, code: str, expires_minutes: int = 30):
        if should_fail["value"]:
            return EmailDeliveryResult(sent=False, provider="brevo", error_code="http_502")
        captured.append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    monkeypatch.setattr(EmailService, "send_verification_code", _flaky_send_verify)
    client = TestClient(app)

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "retry@example.com",
            "password": "StrongPassword123!",
            "full_name": "Retry User",
        },
    )
    assert reg.status_code == 201
    assert reg.json()["email_sent"] is False
    assert len(captured) == 0

    # Provider recovers -> immediate resend succeeds without hitting 60s cooldown
    should_fail["value"] = False
    resent = client.post(
        "/api/v1/auth/resend-verification",
        json={"email": "retry@example.com"},
    )
    assert resent.status_code == 200
    assert len(captured) == 1

    verified = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "retry@example.com", "code": captured[0]},
    )
    assert verified.status_code == 200
    assert verified.json()["access_token"]


def test_concurrent_token_consumption_cannot_reuse_code(sqlite_auth_db, monkeypatch):
    from concurrent.futures import ThreadPoolExecutor

    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    client.post(
        "/api/v1/auth/register",
        json={
            "email": "race@example.com",
            "password": "StrongPassword123!",
            "full_name": "Race User",
        },
    )
    code = captured["verify"][0]

    def _attempt_verify():
        with TestClient(app) as local_client:
            return local_client.post(
                "/api/v1/auth/verify-email",
                json={"email": "race@example.com", "code": code},
            ).status_code

    with ThreadPoolExecutor(max_workers=4) as pool:
        statuses = list(pool.map(lambda _: _attempt_verify(), range(4)))

    assert statuses.count(200) == 1
    assert statuses.count(400) == 3


def test_database_rollback_on_commit_failure(sqlite_auth_db, monkeypatch):
    from sqlalchemy.orm import Session as OrmSession

    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    client.post(
        "/api/v1/auth/register",
        json={
            "email": "rollback@example.com",
            "password": "StrongPassword123!",
            "full_name": "Rollback User",
        },
    )
    code = captured["verify"][0]

    rollback_calls = {"count": 0}
    orig_commit = OrmSession.commit
    orig_rollback = OrmSession.rollback

    def _failing_commit(self):
        raise RuntimeError("simulated commit failure")

    def _tracked_rollback(self):
        rollback_calls["count"] += 1
        return orig_rollback(self)

    monkeypatch.setattr(OrmSession, "commit", _failing_commit)
    monkeypatch.setattr(OrmSession, "rollback", _tracked_rollback)

    with pytest.raises(RuntimeError, match="simulated commit failure"):
        client.post(
            "/api/v1/auth/verify-email",
            json={"email": "rollback@example.com", "code": code},
        )
    assert rollback_calls["count"] >= 1

    # Restore commit -> user remained unverified and code is still usable cleanly
    monkeypatch.setattr(OrmSession, "commit", orig_commit)
    ok = client.post(
        "/api/v1/auth/verify-email",
        json={"email": "rollback@example.com", "code": code},
    )
    assert ok.status_code == 200


def test_rejects_legacy_jwt_without_tv_and_unverified_account_jwt(sqlite_auth_db, monkeypatch):
    from app.core.security import create_access_token

    _capture_codes(monkeypatch)
    client = TestClient(app)

    reg = client.post(
        "/api/v1/auth/register",
        json={
            "email": "legacyjwt@example.com",
            "password": "StrongPassword123!",
            "full_name": "Legacy JWT",
        },
    )
    user_id = reg.json()["user"]["id"]

    # 1. Token with tv=1 for an unverified user must be rejected
    unverified_token = create_access_token(
        subject=user_id,
        secret_key=settings.AUTH_SECRET_KEY,
        expires_minutes=60,
        extra_claims={"email": "legacyjwt@example.com", "tv": 1},
    )
    assert (
        client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {unverified_token}"}).status_code
        == 401
    )

    # Mark user verified directly, then test legacy token WITHOUT tv claim
    with sqlite_auth_db() as db:
        user = db.get(User, user_id)
        user.email_verified = True
        db.commit()

    legacy_token = create_access_token(
        subject=user_id,
        secret_key=settings.AUTH_SECRET_KEY,
        expires_minutes=60,
        extra_claims={"email": "legacyjwt@example.com"},
    )
    assert (
        client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {legacy_token}"}).status_code
        == 401
    )
    # Token WITH tv=1 now succeeds
    assert (
        client.get("/api/v1/auth/me", headers={"Authorization": f"Bearer {unverified_token}"}).status_code
        == 200
    )


def test_background_tasks_scheduled_without_sync_send_and_executes_delivery(sqlite_auth_db, monkeypatch):
    from fastapi import BackgroundTasks
    from app.schemas.auth import ForgotPasswordRequest, ResendVerificationRequest

    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    client.post(
        "/api/v1/auth/register",
        json={
            "email": "bg@example.com",
            "password": "StrongPassword123!",
            "full_name": "Background User",
        },
    )
    with sqlite_auth_db() as db:
        row = db.scalar(select(AuthActionTokenRecord))
        row.created_at = datetime.now(timezone.utc) - timedelta(seconds=61)
        db.commit()

    # 1. Verify resend_verification schedules a task without sending synchronously
    bg_tasks = BackgroundTasks()
    with sqlite_auth_db() as db:
        resp = UserService.resend_verification(
            ResendVerificationRequest(email="bg@example.com"),
            db=db,
            background_tasks=bg_tasks,
        )
    assert resp.message
    assert len(bg_tasks.tasks) == 1
    assert len(captured["verify"]) == 1  # Not sent synchronously yet

    # Running the scheduled background task delivers the email
    bg_tasks.tasks[0].func(*bg_tasks.tasks[0].args, **bg_tasks.tasks[0].kwargs)
    assert len(captured["verify"]) == 2

    # Verify user so forgot_password can be tested too
    client.post(
        "/api/v1/auth/verify-email",
        json={"email": "bg@example.com", "code": captured["verify"][1]},
    )

    # 2. Verify forgot_password schedules a task without sending synchronously
    reset_bg = BackgroundTasks()
    with sqlite_auth_db() as db:
        forgot_resp = UserService.forgot_password(
            ForgotPasswordRequest(email="bg@example.com"),
            db=db,
            background_tasks=reset_bg,
        )
    assert forgot_resp.message
    assert len(reset_bg.tasks) == 1
    assert len(captured["reset"]) == 0  # Not sent synchronously yet

    reset_bg.tasks[0].func(*reset_bg.tasks[0].args, **reset_bg.tasks[0].kwargs)
    assert len(captured["reset"]) == 1


def test_background_failed_delivery_deletes_token_with_fresh_session_for_retry(sqlite_auth_db, monkeypatch):
    captured = _capture_codes(monkeypatch)
    client = TestClient(app)

    client.post(
        "/api/v1/auth/register",
        json={
            "email": "bgfail@example.com",
            "password": "StrongPassword123!",
            "full_name": "BG Fail",
        },
    )
    client.post(
        "/api/v1/auth/verify-email",
        json={"email": "bgfail@example.com", "code": captured["verify"][0]},
    )

    should_fail = {"value": True}
    sent_reset_codes: list[str] = []

    def _flaky_reset(*, to_email: str, full_name: str, code: str, expires_minutes: int = 15):
        if should_fail["value"]:
            return EmailDeliveryResult(sent=False, provider="brevo", error_code="http_503")
        sent_reset_codes.append(code)
        return EmailDeliveryResult(sent=True, provider="brevo")

    monkeypatch.setattr(EmailService, "send_password_reset_code", _flaky_reset)

    # First forgot-password: HTTP returns 200, background task fails -> fresh session deletes token
    first = client.post(
        "/api/v1/auth/forgot-password",
        json={"email": "bgfail@example.com"},
    )
    assert first.status_code == 200
    assert len(sent_reset_codes) == 0

    with sqlite_auth_db() as db:
        remaining = db.scalars(
            select(AuthActionTokenRecord).where(AuthActionTokenRecord.purpose == "password_reset")
        ).all()
        assert remaining == []

    # Provider recovers -> immediate retry succeeds without hitting 60s cooldown
    should_fail["value"] = False
    second = client.post(
        "/api/v1/auth/forgot-password",
        json={"email": "bgfail@example.com"},
    )
    assert second.status_code == 200
    assert len(sent_reset_codes) == 1


def test_background_db_error_rolls_back_and_closes_session(sqlite_auth_db, monkeypatch):
    from app.services.user_service import PASSWORD_RESET_PURPOSE, PendingAuthEmailJob

    monkeypatch.setattr(
        EmailService,
        "send_password_reset_code",
        lambda **kwargs: EmailDeliveryResult(sent=False, provider="brevo", error_code="http_500"),
    )

    events = {"rollback": 0, "close": 0}

    class _FailingBgSession:
        def execute(self, *args, **kwargs):
            return None

        def commit(self):
            raise RuntimeError("background commit failed")

        def rollback(self):
            events["rollback"] += 1

        def close(self):
            events["close"] += 1

    monkeypatch.setattr("app.services.user_service.SessionLocal", lambda: _FailingBgSession())

    # Must not raise out of background task, and must rollback + close fresh session
    UserService.execute_pending_email_job(
        PendingAuthEmailJob(
            token_id="tok_bg_fail",
            purpose=PASSWORD_RESET_PURPOSE,
            to_email="user@example.com",
            full_name="Test User",
            code="123456",
            expires_minutes=15,
            use_memory_store=False,
        )
    )
    assert events["rollback"] == 1
    assert events["close"] == 1
