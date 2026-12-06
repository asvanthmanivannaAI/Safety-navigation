"""API v1 package"""
from fastapi import APIRouter
from app.api.v1.endpoints import (
    admin,
    assistant,
    auth,
    health,
    help_points,
    profile,
    reports,
    safety,
    sos,
)

api_router = APIRouter()
api_router.include_router(health.router, prefix="/health", tags=["Health & Status"])
api_router.include_router(auth.router, prefix="/auth", tags=["Authentication"])
api_router.include_router(profile.router, prefix="/profile", tags=["Profile & Contacts"])
api_router.include_router(safety.router, prefix="/safety", tags=["AI Safety Scoring"])
api_router.include_router(sos.router, prefix="/sos", tags=["Emergency SOS"])
api_router.include_router(reports.router, prefix="/reports", tags=["Community Safety Reports"])
api_router.include_router(help_points.router, prefix="/help-points", tags=["Nearby Help Points"])
api_router.include_router(assistant.router, prefix="/assistant", tags=["AI Safety Assistant"])
api_router.include_router(admin.router, prefix="/admin", tags=["Administrator Audit Logs"])
