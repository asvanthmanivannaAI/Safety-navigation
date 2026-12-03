"""
AI Safety Assistant Endpoints (Phase 2 – Stage 3).
"""
from fastapi import APIRouter, HTTPException, status

from app.schemas.assistant import (
    AssistantChatRequest,
    AssistantChatResponse,
    AssistantStatusResponse,
)
from app.services.assistant_service import AiAssistantService

router = APIRouter()


@router.get(
    "/status",
    response_model=AssistantStatusResponse,
    status_code=status.HTTP_200_OK,
    summary="Check AI Safety Assistant configuration and privacy capabilities",
)
def get_assistant_status():
    """Returns whether online AI is configured and reiterates safety/privacy boundaries."""
    return AiAssistantService.get_status()


@router.post(
    "/chat",
    response_model=AssistantChatResponse,
    status_code=status.HTTP_200_OK,
    summary="Send a safety or app-guide query to SafeRoute's AI Safety Assistant",
)
async def chat_with_assistant(request: AssistantChatRequest):
    """
    Processes user safety questions via configured backend AI provider, with optional
    consent-gated OpenStreetMap help points and graceful fallback signaling.
    """
    try:
        return await AiAssistantService.chat(request)
    except PermissionError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_CONTENT,
            detail=str(exc),
        ) from exc
