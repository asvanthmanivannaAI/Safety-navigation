"""
Authentication Endpoints for SafeRoute (/api/v1/auth).
"""
from typing import Optional
from fastapi import APIRouter, Depends, Header, HTTPException, status
from sqlalchemy.orm import Session

from app.db.session import get_optional_db
from app.schemas.auth import AuthResponse, LoginRequest, RegisterRequest, UserSummary
from app.services.user_service import UserService

router = APIRouter()


def get_current_user_id(
    authorization: Optional[str] = Header(default=None),
    db: Optional[Session] = Depends(get_optional_db),
) -> str:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing or invalid Bearer token.",
        )
    token = authorization.split(" ", 1)[1].strip()
    try:
        return UserService.resolve_user_id_from_token(token, db=db)
    except PermissionError as exc:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(exc),
        )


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
        return UserService.register(request, db=db)
    except ValueError as exc:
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
        return UserService.login(request, db=db)
    except PermissionError as exc:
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
