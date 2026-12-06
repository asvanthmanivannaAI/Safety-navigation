"""
Health and Status check endpoints
"""
from datetime import datetime, timezone
from fastapi import APIRouter
from sqlalchemy import text

from app.core.config import settings
from app.db.session import get_engine
from app.services.admin_audit_service import AdminAuditService

router = APIRouter()


def _check_database_readiness() -> dict:
    if not settings.is_database_configured():
        return {
            "configured": False,
            "connected": False,
            "dialect": None,
            "status": "unconfigured",
        }
    engine = get_engine()
    if engine is None:
        return {
            "configured": False,
            "connected": False,
            "dialect": None,
            "status": "unconfigured",
        }
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return {
            "configured": True,
            "connected": True,
            "dialect": engine.dialect.name,
            "status": "connected",
        }
    except Exception:
        AdminAuditService.record_event(
            category="service_health",
            action="database_health_check_failed",
            outcome="error",
            actor_type="system",
            summary="Database connectivity probe failed during /health/ check.",
        )
        return {
            "configured": True,
            "connected": False,
            "dialect": engine.dialect.name,
            "status": "unavailable",
        }


@router.get("/")
def get_health_status():
    """
    Returns API health status, tagline, server timestamp, database readiness, and AI status.
    """
    return {
        "status": "healthy",
        "service": "SafeRoute Backend API",
        "tagline": "Navigate with confidence. Reach help when it matters.",
        "version": "1.0.0",
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "database": _check_database_readiness(),
        "ai": {
            "provider": settings.AI_PROVIDER,
            "model": settings.AI_MODEL,
            "configured": settings.is_ai_configured(),
        },
    }
