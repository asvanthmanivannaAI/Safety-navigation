"""
Emergency SOS Endpoints for SafeRoute (Stage 8).
"""
from typing import Optional
from fastapi import APIRouter, Body, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.db.session import get_optional_db
from app.schemas.sos import (
    SosActionRequest,
    SosAlertResponse,
    SosGatewayStatusResponse,
    SosTriggerRequest,
)
from app.services.sos_service import SosService

router = APIRouter()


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
    db: Optional[Session] = Depends(get_optional_db),
):
    """Validates explicit user consent, builds Google Maps link, and returns honest delivery state."""
    try:
        return SosService.trigger_alert(request, db=db)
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
        return SosService.cancel_alert(
            alert_id,
            reason=action.reason if action else None,
            db=db,
        )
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
        return SosService.stop_alert(
            alert_id,
            reason=action.reason if action else None,
            db=db,
        )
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
        return SosService.record_device_handoff(alert_id, channel=channel, db=db)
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
    db: Optional[Session] = Depends(get_optional_db),
):
    bounded_limit = max(1, min(100, limit))
    return {"events": SosService.list_recent_events(alert_id=alert_id, limit=bounded_limit, db=db)}


@router.get(
    "/{alert_id}",
    response_model=SosAlertResponse,
    status_code=status.HTTP_200_OK,
    summary="Retrieve SOS alert status",
)
def get_sos_alert(
    alert_id: str,
    db: Optional[Session] = Depends(get_optional_db),
):
    alert = SosService.get_alert(alert_id, db=db)
    if alert is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="SOS alert not found.")
    return alert
