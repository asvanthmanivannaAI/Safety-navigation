"""
Health and Status check endpoints
"""
from fastapi import APIRouter
from datetime import datetime, timezone

router = APIRouter()

@router.get("/")
def get_health_status():
    """
    Returns API health status, tagline, and server timestamp.
    """
    return {
        "status": "healthy",
        "service": "SafeRoute Backend API",
        "tagline": "Navigate with confidence. Reach help when it matters.",
        "version": "1.0.0",
        "timestamp": datetime.now(timezone.utc).isoformat()
    }
