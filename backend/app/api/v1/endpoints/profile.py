"""
User Profile, Emergency Contacts, Preferences, and Consent-Gated Route History
Endpoints (/api/v1/profile).
"""
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.v1.endpoints.auth import get_current_user_id
from app.db.session import get_optional_db
from app.schemas.auth import (
    EmergencyContactResponseItem,
    EmergencyContactsSyncRequest,
    PreferencesModel,
    PreferencesUpdateRequest,
    ProfileUpdateRequest,
    RouteHistoryCreateRequest,
    RouteHistoryItem,
    UserDataSnapshotResponse,
)
from app.services.admin_audit_service import AdminAuditService
from app.services.user_service import UserService

router = APIRouter()


@router.get(
    "/me",
    response_model=UserDataSnapshotResponse,
    status_code=status.HTTP_200_OK,
    summary="Get full authenticated user profile, contacts, preferences, and route history",
)
def get_my_profile(
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        return UserService.get_snapshot(user_id, db=db)
    except KeyError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc))


@router.patch(
    "/me",
    response_model=UserDataSnapshotResponse,
    status_code=status.HTTP_200_OK,
    summary="Update authenticated user's profile fields",
)
def update_my_profile(
    request: ProfileUpdateRequest,
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        return UserService.update_profile(user_id, request, db=db)
    except KeyError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc))


@router.put(
    "/contacts",
    response_model=List[EmergencyContactResponseItem],
    status_code=status.HTTP_200_OK,
    summary="Sync trusted emergency contacts for the authenticated user",
)
def sync_emergency_contacts(
    request: EmergencyContactsSyncRequest,
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        items = UserService.sync_contacts(user_id, request, db=db)
        AdminAuditService.record_event(
            category="contacts_sync",
            action="sync_emergency_contacts",
            outcome="success",
            actor_type="user",
            actor_id=user_id,
            target_type="emergency_contacts",
            target_id=user_id,
            summary=f"Synchronized {len(items)} trusted emergency contacts.",
            db=db,
        )
        return items
    except KeyError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc))


@router.patch(
    "/preferences",
    response_model=PreferencesModel,
    status_code=status.HTTP_200_OK,
    summary="Update safety and privacy preferences",
)
def update_preferences(
    request: PreferencesUpdateRequest,
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        return UserService.update_preferences(user_id, request, db=db)
    except KeyError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc))


@router.post(
    "/route-history",
    status_code=status.HTTP_200_OK,
    summary="Record a route safety evaluation when user has consented to history storage",
)
def record_route_history(
    request: RouteHistoryCreateRequest,
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    item: Optional[RouteHistoryItem] = UserService.record_route_history(user_id, request, db=db)
    if item is None:
        return {
            "recorded": False,
            "reason": "Route history storage is disabled in user privacy preferences.",
        }
    return {"recorded": True, "item": item.model_dump(mode="json")}


@router.delete(
    "/route-history",
    status_code=status.HTTP_200_OK,
    summary="Delete all stored route safety history for the authenticated user",
)
def clear_route_history(
    user_id: str = Depends(get_current_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    deleted = UserService.clear_route_history(user_id, db=db)
    return {"deleted_count": deleted}
