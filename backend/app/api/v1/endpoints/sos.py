"""
Emergency SOS Endpoints for SafeRoute (Stage 8).
"""
from typing import Optional
from fastapi import APIRouter, Body, Depends, Header, HTTPException, status
from sqlalchemy.orm import Session

from app.api.v1.endpoints.auth import get_optional_authenticated_user_id
from app.core.config import settings
from app.core.security import verify_secret_token
from app.db.session import get_optional_db
from app.schemas.sos import (
    SosActionRequest,
    SosAlertResponse,
    SosGatewayStatusResponse,
    SosTriggerRequest,
)
from app.services.admin_audit_service import AdminAuditService
from app.services.sos_service import SosService

router = APIRouter()


def _is_valid_admin(x_admin_token: Optional[str]) -> bool:
    return settings.is_admin_configured() and verify_secret_token(
        x_admin_token,
        settings.ADMIN_API_KEY,
        reject_weak=True,
    )


@router.get(
    "/status",
    response_model=SosGatewayStatusResponse,
    status_code=status.HTTP_200_OK,
    summary="Check SOS gateway and integration capabilities",
)
def get_sos_status():
    """Returns honest status regarding SMS gateway and emergency dispatch capabilities."""
    return SosService.get_gateway_status()


@router.post(
    "/trigger",
    response_model=SosAlertResponse,
    status_code=status.HTTP_200_OK,
    summary="Prepare and record a consent-confirmed SOS alert",
)
def trigger_sos_alert(
    request: SosTriggerRequest,
    auth_user_id: Optional[str] = Depends(get_optional_authenticated_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    """Validates explicit user consent, builds Google Maps link, and returns honest delivery state."""
    try:
        res = SosService.trigger_alert(request, db=db, user_id=auth_user_id)
        AdminAuditService.record_event(
            category="sos_lifecycle",
            action="sos_triggered",
            outcome="success",
            actor_type="user" if auth_user_id else "guest",
            actor_id=auth_user_id,
            target_type="sos_alert",
            target_id=res.alert_id,
            summary=f"SOS alert prepared (status={res.status}).",
            db=db,
        )
        return res
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e),
        )


@router.post(
    "/{alert_id}/cancel",
    response_model=SosAlertResponse,
    status_code=status.HTTP_200_OK,
    summary="Cancel an active or pending SOS alert",
)
def cancel_sos_alert(
    alert_id: str,
    action: Optional[SosActionRequest] = Body(default=None),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        res = SosService.cancel_alert(
            alert_id,
            reason=action.reason if action else None,
            db=db,
        )
        owner_id = SosService.get_alert_owner_id(alert_id, db=db)
        AdminAuditService.record_event(
            category="sos_lifecycle",
            action="sos_cancelled",
            outcome="success",
            actor_type="user" if owner_id else "guest",
            actor_id=owner_id,
            target_type="sos_alert",
            target_id=alert_id,
            summary="SOS alert cancelled by user.",
            db=db,
        )
        return res
    except KeyError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))


@router.post(
    "/{alert_id}/stop",
    response_model=SosAlertResponse,
    status_code=status.HTTP_200_OK,
    summary="Stop an active SOS alert",
)
def stop_sos_alert(
    alert_id: str,
    action: Optional[SosActionRequest] = Body(default=None),
    db: Optional[Session] = Depends(get_optional_db),
):
    try:
        res = SosService.stop_alert(
            alert_id,
            reason=action.reason if action else None,
            db=db,
        )
        owner_id = SosService.get_alert_owner_id(alert_id, db=db)
        AdminAuditService.record_event(
            category="sos_lifecycle",
            action="sos_stopped",
            outcome="success",
            actor_type="user" if owner_id else "guest",
            actor_id=owner_id,
            target_type="sos_alert",
            target_id=alert_id,
            summary="SOS alert stopped by user.",
            db=db,
        )
        return res
    except KeyError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))


@router.post(
    "/{alert_id}/handoff",
    response_model=SosAlertResponse,
    status_code=status.HTTP_200_OK,
    summary="Record user-confirmed device messaging or share handoff",
)
def record_device_handoff(
    alert_id: str,
    action: Optional[SosActionRequest] = Body(default=None),
    db: Optional[Session] = Depends(get_optional_db),
):
    channel = (action.channel if action and action.channel else "device_sms")
    try:
        res = SosService.record_device_handoff(alert_id, channel=channel, db=db)
        owner_id = SosService.get_alert_owner_id(alert_id, db=db)
        AdminAuditService.record_event(
            category="sos_lifecycle",
            action="sos_device_handoff",
            outcome="success",
            actor_type="user" if owner_id else "guest",
            actor_id=owner_id,
            target_type="sos_alert",
            target_id=alert_id,
            summary=f"Recorded device SOS handoff via {channel}.",
            db=db,
        )
        return res
    except KeyError as e:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(e))


@router.get(
    "/events",
    status_code=status.HTTP_200_OK,
    summary="List recent SOS audit events",
)
def list_sos_events(
    alert_id: Optional[str] = None,
    limit: int = 25,
    x_admin_token: Optional[str] = Header(default=None, alias="X-Admin-Token"),
    auth_user_id: Optional[str] = Depends(get_optional_authenticated_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    is_admin = _is_valid_admin(x_admin_token)
    if not is_admin and not auth_user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication or administrator authorization required to view SOS events.",
        )

    bounded_limit = max(1, min(100, limit))
    if not is_admin:
        if alert_id is None:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Specify your own alert_id or provide administrator authorization.",
            )
        alert = SosService.get_alert(alert_id, db=db)
        if alert is None:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="SOS alert not found.",
            )
        owner_id = SosService.get_alert_owner_id(alert_id, db=db)
        if owner_id != auth_user_id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to view events for this SOS alert.",
            )

    return {"events": SosService.list_recent_events(alert_id=alert_id, limit=bounded_limit, db=db)}


@router.get(
    "/{alert_id}",
    response_model=SosAlertResponse,
    status_code=status.HTTP_200_OK,
    summary="Retrieve SOS alert status",
)
def get_sos_alert(
    alert_id: str,
    x_admin_token: Optional[str] = Header(default=None, alias="X-Admin-Token"),
    auth_user_id: Optional[str] = Depends(get_optional_authenticated_user_id),
    db: Optional[Session] = Depends(get_optional_db),
):
    alert = SosService.get_alert(alert_id, db=db)
    if alert is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="SOS alert not found.")
    owner_id = SosService.get_alert_owner_id(alert_id, db=db)
    if owner_id is not None and not _is_valid_admin(x_admin_token):
        if not auth_user_id:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Authentication required to view this SOS alert.",
            )
        if owner_id != auth_user_id:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to view this SOS alert.",
            )
    return alert
