"""
Pydantic schemas for Stage 3 – AI Safety Assistant.
"""
from typing import List, Literal, Optional
from pydantic import BaseModel, Field

from app.schemas.help_point import HelpPointItem


class ChatHistoryItem(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(..., min_length=1, max_length=1200)


class AssistantChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=600)
    history: List[ChatHistoryItem] = Field(default_factory=list, max_length=8)
    language_code: str = Field("en", min_length=2, max_length=16)
    include_nearby_help: bool = Field(
        False,
        description="Explicit opt-in flag. Must remain False by default.",
    )
    location_consent_confirmed: bool = Field(
        False,
        description="Explicit user consent required before using approximate coordinates for OSM help points.",
    )
    approx_lat: Optional[float] = Field(None, ge=-90.0, le=90.0)
    approx_lng: Optional[float] = Field(None, ge=-180.0, le=180.0)
    help_category: Optional[Literal["police", "hospital"]] = None


class AssistantStatusResponse(BaseModel):
    status: Literal["online_ready", "offline_fallback_only"]
    online_ai_configured: bool
    provider: str
    model: str
    supports_multilingual: bool = True
    location_sharing_default_off: bool = True
    can_trigger_actions: bool = False
    disclaimer: str
    notice: str


class AssistantChatResponse(BaseModel):
    reply: str
    mode: Literal["online_ai", "fallback_required"]
    online_ai_used: bool
    provider: str
    model: str
    language_code: str
    disclaimer: str
    fallback_reason: Optional[str] = None
    nearby_help_included: bool = False
    nearby_help_points: List[HelpPointItem] = Field(default_factory=list)
    nearby_help_notice: Optional[str] = None
    safety_guarantees_made: bool = False
    can_trigger_actions: bool = False
