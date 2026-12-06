"""
Authentication Endpoints for SafeRoute (/api/v1/auth).
"""
from typing import Optional
from fastapi import APIRouter, BackgroundTasks, Depends, Header, HTTPException, Request, status
from sqlalchemy.orm import Session

from app.core.security import InMemoryRateLimiter
from app.db.session import get_optional_db
from app.schemas.auth import (
    AuthResponse,
    ForgotPasswordRequest,
    GenericAuthMessageResponse,
    LoginRequest,
    RegisterRequest,
    ResendVerificationRequest,
    ResetPasswordRequest,
    UserSummary,
    VerifyEmailRequest,
)
from app.services.admin_audit_service import AdminAuditService
from app.services.user_service import (
    EmailNotVerifiedError,
    UserService,
)

router = APIRouter()
_auth_action_limiter = InMemoryRateLimiter(max_requests_per_minute=20)


def _enforce_auth_action_rate_limit(request: Request, action: str) -> None:
    client_host = request.client.host if request.client else "unknown"
    allowed, _retry_after = _auth_action_limiter.check_and_record(f"{action}:{client_host}")
    if not allowed:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Too many requests. Please wait a moment and try again.",
        )


def get_current_user_id(
    authorization: Optional[str] = Header(default=None),
    db: Optional[Session] = Depends(get_optional_db),
) -> str:
    if not authorization or not authorization.lower().startswith("bearer "):
        AdminAuditService.record_event(
            category="auth_failure",
            action="missing_bearer_token",
            outcome="denied",
            actor_type="anonymous",
            summary="Rejected request with missing or malformed Bearer token.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing or invalid Bearer token.",
        )
    token = authorization.split(" ", 1)[1].strip()
    try:
        return UserService.resolve_user_id_from_token(token, db=db)
    except EmailNotVerifiedError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="user_login_unverified",
            outcome="denied",
            actor_type="anonymous",
            summary="Login rejected because email address is not verified.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=str(exc),
        )
    except PermissionError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="invalid_bearer_token",
            outcome="denied",
            actor_type="anonymous",
            summary="Rejected request with invalid or expired JWT.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc),
        )


def get_optional_authenticated_user_id(
    authorization: Optional[str] = Header(default=None),
    db: Optional[Session] = Depends(get_optional_db),
) -> Optional[str]:
    if not authorization or not authorization.lower().startswith("bearer "):
        return None
    token = authorization.split(" ", 1)[1].strip()
    try:
        return UserService.resolve_user_id_from_token(token, db=db)
    except PermissionError:
        return None


@router.post(
    "/register",
    response_model=AuthResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create a SafeRoute account and issue a Bearer JWT",
)
def register(
    request: RegisterRequest,
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        res = UserService.register(request, db=db)
        AdminAuditService.record_event(
            category="auth",
            action="user_register",
            outcome="success",
            actor_type="user",
            actor_id=res.user.id,
            target_type="user",
            target_id=res.user.id,
            summary="New user account registered.",
            db=db,
        )
        return res
    except ValueError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="user_register_conflict",
            outcome="denied",
            actor_type="anonymous",
            summary="Registration rejected due to duplicate email.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(exc),
        )


@router.post(
    "/login",
    response_model=AuthResponse,
    status_code=status.HTTP_200_OK,
    summary="Authenticate with email and password",
)
def login(
    request: LoginRequest,
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        res = UserService.login(request, db=db)
        AdminAuditService.record_event(
            category="auth",
            action="user_login",
            outcome="success",
            actor_type="user",
            actor_id=res.user.id,
            target_type="user",
            target_id=res.user.id,
            summary="User authenticated successfully.",
            db=db,
        )
        return res
    except EmailNotVerifiedError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="user_login_unverified",
            outcome="denied",
            actor_type="anonymous",
            summary="Login rejected because email address is not verified.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=str(exc),
        )
    except PermissionError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="user_login_failed",
            outcome="denied",
            actor_type="anonymous",
            summary="Failed login attempt (invalid credentials).",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc),
        )


@router.get(
    "/me",
    response_model=UserSummary,
    status_code=status.HTTP_200_OK,
    summary="Return the currently authenticated user summary",
)
def me(
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        return UserService.get_snapshot(user_id, db=db).user
    except KeyError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc))


@router.post(
    "/verify-email",
    response_model=AuthResponse,
    status_code=status.HTTP_200_OK,
    summary="Verify email address with a 6-digit code and issue a Bearer JWT",
)
def verify_email(
    request: VerifyEmailRequest,
    http_request: Request,
    db: Optional[Session] = Depends(get_optional_db),
):
    _enforce_auth_action_rate_limit(http_request, "verify_email")
    try:
        res = UserService.verify_email(request, db=db)
        AdminAuditService.record_event(
            category="auth",
            action="email_verify_success",
            outcome="success",
            actor_type="user",
            actor_id=res.user.id,
            target_type="user",
            target_id=res.user.id,
            summary="User email verified successfully.",
            db=db,
        )
        return res
    except ValueError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="email_verify_failed",
            outcome="denied",
            actor_type="anonymous",
            summary="Email verification rejected due to invalid, expired, or locked code.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        )


@router.post(
    "/resend-verification",
    response_model=GenericAuthMessageResponse,
    status_code=status.HTTP_200_OK,
    summary="Resend a 6-digit email verification code",
)
def resend_verification(
    request: ResendVerificationRequest,
    background_tasks: BackgroundTasks,
    http_request: Request,
    db: Optional[Session] = Depends(get_optional_db),
):
    _enforce_auth_action_rate_limit(http_request, "resend_verification")
    res = UserService.resend_verification(request, db=db, background_tasks=background_tasks)
    AdminAuditService.record_event(
        category="auth",
        action="verification_resend",
        outcome="success",
        actor_type="anonymous",
        summary="Verification resend processed.",
        db=db,
    )
    return res


@router.post(
    "/forgot-password",
    response_model=GenericAuthMessageResponse,
    status_code=status.HTTP_200_OK,
    summary="Request a 6-digit password reset code",
)
def forgot_password(
    request: ForgotPasswordRequest,
    background_tasks: BackgroundTasks,
    http_request: Request,
    db: Optional[Session] = Depends(get_optional_db),
):
    _enforce_auth_action_rate_limit(http_request, "forgot_password")
    res = UserService.forgot_password(request, db=db, background_tasks=background_tasks)
    AdminAuditService.record_event(
        category="auth",
        action="password_reset_requested",
        outcome="success",
        actor_type="anonymous",
        summary="Password reset request processed.",
        db=db,
    )
    return res


@router.post(
    "/reset-password",
    response_model=GenericAuthMessageResponse,
    status_code=status.HTTP_200_OK,
    summary="Reset password with a 6-digit code",
)
def reset_password(
    request: ResetPasswordRequest,
    http_request: Request,
    db: Optional[Session] = Depends(get_optional_db),
):
    _enforce_auth_action_rate_limit(http_request, "reset_password")
    try:
        res = UserService.reset_password(request, db=db)
        AdminAuditService.record_event(
            category="auth",
            action="password_reset_success",
            outcome="success",
            actor_type="anonymous",
            summary="Password reset completed and active sessions invalidated.",
            db=db,
        )
        return res
    except ValueError as exc:
        AdminAuditService.record_event(
            category="auth_failure",
            action="password_reset_failed",
            outcome="denied",
            actor_type="anonymous",
            summary="Password reset rejected due to invalid, expired, or locked code.",
            db=db,
        )
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        )
