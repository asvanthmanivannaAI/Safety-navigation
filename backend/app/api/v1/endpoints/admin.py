"""
Administrator-Only Endpoints (/api/v1/admin).
Strictly isolated from ordinary user and moderator authorization.
"""
from datetime import datetime
from typing import Optional
from fastapi import APIRouter, Depends, Header, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import verify_secret_token
from app.db.session import get_optional_db
from app.services.admin_audit_service import AdminAuditService

router = APIRouter()


def require_admin_actor(
    x_admin_token: Optional[str] = Header(default=None, alias="X-Admin-Token"),
    x_admin_actor: Optional[str] = Header(default=None, alias="X-Admin-Actor"),
) -> str:
    """
    Verifies administrator identity using a dedicated server-side admin key
    (SAFEROUTE_ADMIN_KEY) with constant-time comparison.
    Rejects missing, weak, default, user JWT, or moderator tokens.
    """
    if not settings.is_admin_configured():
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Administrator access is not configured on this server.",
        )

    if not verify_secret_token(x_admin_token, settings.ADMIN_API_KEY, reject_weak=True):
        AdminAuditService.record_event(
            category="auth_failure",
            action="admin_auth_denied",
            outcome="denied",
            actor_type="anonymous",
            summary="Denied administrator access attempt (missing or invalid admin token).",
        )
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Administrator authorization required.",
        )

    raw_actor = (x_admin_actor or "primary_admin").strip()
    sanitized_actor = "".join(
        ch for ch in raw_actor if ch.isalnum() or ch in ("_", "-", ".", "@")
    )[:64]
    return f"admin:{sanitized_actor or 'primary_admin'}"


@router.get(
    "/logs",
    status_code=status.HTTP_200_OK,
    summary="Query persistent administrator audit logs",
)
def get_admin_audit_logs(
    category: Optional[str] = Query(default=None, max_length=48),
    start_date: Optional[datetime] = Query(default=None),
    end_date: Optional[datetime] = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=50, ge=1, le=200),
    admin_actor: str = Depends(require_admin_actor),
    db: Optional[Session] = Depends(get_optional_db),
):
    AdminAuditService.record_event(
        category="admin_action",
        action="view_audit_logs",
        outcome="success",
        actor_type="admin",
        actor_id=admin_actor,
        target_type="admin_audit_logs",
        summary=f"Administrator queried audit logs (category={category or 'all'}, page={page}).",
        db=db,
    )
    return AdminAuditService.query_logs(
        category=category,
        start_date=start_date,
        end_date=end_date,
        page=page,
        page_size=page_size,
        db=db,
    )
