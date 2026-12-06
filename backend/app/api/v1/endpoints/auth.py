"""
Authentication Endpoints for SafeRoute (/api/v1/auth).
"""
from typing import Optional
from fastapi import APIRouter, Depends, Header, HTTPException, status
from sqlalchemy.orm import Session

from app.db.session import get_optional_db
from app.schemas.auth import AuthResponse, LoginRequest, RegisterRequest, UserSummary
from app.services.admin_audit_service import AdminAuditService
from app.services.user_service import UserService

router = APIRouter()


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
