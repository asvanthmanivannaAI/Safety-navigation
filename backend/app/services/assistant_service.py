"""
Backend AI Safety Assistant Service (Phase 2 – Stage 3).
Provides a configurable provider adapter (default: Google Gemini API) with
strict privacy, grounding, and action-isolation guardrails.
"""
from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional
import httpx

from app.core.config import Settings, settings
from app.schemas.assistant import (
    AssistantChatRequest,
    AssistantChatResponse,
    AssistantStatusResponse,
    ChatHistoryItem,
)
from app.schemas.help_point import HelpPointItem
from app.services.admin_audit_service import AdminAuditService
from app.services.help_points_service import HelpPointsService, OSM_SOURCE_NOTICE
from app.services.safety_scoring import DISCLAIMER_TEXT, SafetyScoringEngine

ASSISTANT_SAFETY_DISCLAIMER = (
    "AI responses provide informational guidance only. They do not guarantee personal safety, "
    "contact police, or trigger SOS alerts. In immediate danger, call 112 or open the SOS tab."
)


class ProviderUnavailableError(Exception):
    """Raised when the configured AI provider cannot complete a request."""

    def __init__(self, reason_code: str, public_message: str):
        super().__init__(public_message)
        self.reason_code = reason_code
        self.public_message = public_message


class BaseAiProviderAdapter(ABC):
    """Provider-agnostic interface for backend LLM chat completions."""

    @abstractmethod
    async def generate_reply(
        self,
        *,
        system_prompt: str,
        history: List[ChatHistoryItem],
        user_message: str,
    ) -> str:
        """Send a bounded, sanitized prompt to the upstream LLM and return text."""


class GeminiProviderAdapter(BaseAiProviderAdapter):
    """Google Gemini API REST adapter over httpx using header authentication."""

    def __init__(
        self,
        *,
        api_key: str,
        model: str,
        base_url: str,
        timeout_seconds: float,
        max_output_tokens: int,
    ):
        self._api_key = api_key
        self._model = model
        self._base_url = base_url.rstrip("/")
        self._timeout_seconds = timeout_seconds
        self._max_output_tokens = max_output_tokens

    def build_endpoint_url(self) -> str:
        return f"{self._base_url}/models/{self._model}:generateContent"

    def build_payload(
        self,
        *,
        system_prompt: str,
        history: List[ChatHistoryItem],
        user_message: str,
    ) -> Dict[str, Any]:
        contents: List[Dict[str, Any]] = []
        for item in history:
            role = "model" if item.role == "assistant" else "user"
            contents.append({"role": role, "parts": [{"text": item.content}]})
        contents.append({"role": "user", "parts": [{"text": user_message}]})

        return {
            "systemInstruction": {"parts": [{"text": system_prompt}]},
            "contents": contents,
            "generationConfig": {
                "temperature": 0.4,
                "maxOutputTokens": self._max_output_tokens,
            },
        }

    async def generate_reply(
        self,
        *,
        system_prompt: str,
        history: List[ChatHistoryItem],
        user_message: str,
    ) -> str:
        url = self.build_endpoint_url()
        headers = {
            "Content-Type": "application/json",
            "x-goog-api-key": self._api_key,
        }
        payload = self.build_payload(
            system_prompt=system_prompt,
            history=history,
            user_message=user_message,
        )

        data = await _post_provider_json(
            url=url,
            headers=headers,
            payload=payload,
            timeout_seconds=self._timeout_seconds,
        )
        text = _extract_gemini_text(data)
        if not text:
            raise ProviderUnavailableError(
                "empty_response",
                "AI service returned an empty response. Using offline safety guidance instead.",
            )
        return text


class OpenAiCompatibleProviderAdapter(BaseAiProviderAdapter):
    """Configurable OpenAI-compatible chat completions adapter for future providers."""

    def __init__(
        self,
        *,
        api_key: str,
        model: str,
        base_url: str,
        timeout_seconds: float,
        max_output_tokens: int,
    ):
        self._api_key = api_key
        self._model = model
        self._base_url = base_url.rstrip("/")
        self._timeout_seconds = timeout_seconds
        self._max_output_tokens = max_output_tokens

    def build_endpoint_url(self) -> str:
        if self._base_url.endswith("/chat/completions"):
            return self._base_url
        return f"{self._base_url}/chat/completions"

    async def generate_reply(
        self,
        *,
        system_prompt: str,
        history: List[ChatHistoryItem],
        user_message: str,
    ) -> str:
        url = self.build_endpoint_url()
        headers = {
            "Content-Type": "application/json",
            "Authorization": f"Bearer {self._api_key}",
        }
        messages: List[Dict[str, str]] = [{"role": "system", "content": system_prompt}]
        for item in history:
            messages.append({"role": item.role, "content": item.content})
        messages.append({"role": "user", "content": user_message})

        payload = {
            "model": self._model,
            "messages": messages,
            "temperature": 0.4,
            "max_tokens": self._max_output_tokens,
        }
        data = await _post_provider_json(
            url=url,
            headers=headers,
            payload=payload,
            timeout_seconds=self._timeout_seconds,
        )
        choices = data.get("choices") or []
        if choices and isinstance(choices[0], dict):
            msg = choices[0].get("message") or {}
            content = str(msg.get("content") or "").strip()
            if content:
                return content
        raise ProviderUnavailableError(
            "empty_response",
            "AI service returned an empty response. Using offline safety guidance instead.",
        )


async def _post_provider_json(
    *,
    url: str,
    headers: Dict[str, str],
    payload: Dict[str, Any],
    timeout_seconds: float,
) -> Dict[str, Any]:
    """Perform a bounded HTTP POST without ever leaking credentials in errors."""
    try:
        async with httpx.AsyncClient(timeout=httpx.Timeout(timeout_seconds)) as client:
            response = await client.post(url, headers=headers, json=payload)
    except httpx.TimeoutException as exc:
        raise ProviderUnavailableError(
            "provider_timeout",
            "Live AI took too long to respond. Showing offline guidance instead.",
        ) from exc
    except httpx.RequestError as exc:
        raise ProviderUnavailableError(
            "network_unavailable",
            "Could not reach the live AI provider. Showing offline guidance instead.",
        ) from exc

    if response.status_code == 429:
        raise ProviderUnavailableError(
            "provider_rate_limited",
            "Live AI is temporarily busy (rate limit reached). Showing offline guidance instead.",
        )
    if response.status_code in (401, 403):
        raise ProviderUnavailableError(
            "provider_auth_error",
            "Live AI credentials could not be verified on the server. Showing offline guidance instead.",
        )
    if response.status_code >= 400:
        raise ProviderUnavailableError(
            "provider_error",
            "Live AI returned an unexpected error. Showing offline guidance instead.",
        )

    try:
        data = response.json()
    except ValueError as exc:
        raise ProviderUnavailableError(
            "invalid_response",
            "Live AI returned an unreadable response. Showing offline guidance instead.",
        ) from exc

    if not isinstance(data, dict):
        raise ProviderUnavailableError(
            "invalid_response",
            "Live AI returned an unexpected format. Showing offline guidance instead.",
        )
    return data


def _extract_gemini_text(data: Dict[str, Any]) -> str:
    candidates = data.get("candidates") or []
    if not candidates or not isinstance(candidates[0], dict):
        return ""
    content = candidates[0].get("content") or {}
    parts = content.get("parts") or []
    texts = [str(part.get("text", "")).strip() for part in parts if isinstance(part, dict)]
    return "\n".join(t for t in texts if t).strip()


class AiAssistantService:
    """Orchestrates grounded safety Q&A, OSM help enrichment, and fallback signaling."""

    @staticmethod
    def get_provider_adapter(cfg: Settings = settings) -> Optional[BaseAiProviderAdapter]:
        if not cfg.is_ai_configured():
            return None
        if cfg.AI_PROVIDER == "openai_compatible":
            return OpenAiCompatibleProviderAdapter(
                api_key=cfg.AI_API_KEY,
                model=cfg.AI_MODEL,
                base_url=cfg.AI_OPENAI_BASE_URL,
                timeout_seconds=cfg.AI_TIMEOUT_SECONDS,
                max_output_tokens=cfg.AI_MAX_OUTPUT_TOKENS,
            )
        return GeminiProviderAdapter(
            api_key=cfg.AI_API_KEY,
            model=cfg.AI_MODEL,
            base_url=cfg.AI_GEMINI_BASE_URL,
            timeout_seconds=cfg.AI_TIMEOUT_SECONDS,
            max_output_tokens=cfg.AI_MAX_OUTPUT_TOKENS,
        )

    @staticmethod
    def get_status(cfg: Settings = settings) -> AssistantStatusResponse:
        configured = cfg.is_ai_configured()
        notice = (
            f"Online AI is ready via {cfg.AI_PROVIDER} ({cfg.AI_MODEL})."
            if configured
            else "Live AI API key is not configured on the backend; SafeRoute will use Offline Guidance."
        )
        return AssistantStatusResponse(
            status="online_ready" if configured else "offline_fallback_only",
            online_ai_configured=configured,
            provider=cfg.AI_PROVIDER,
            model=cfg.AI_MODEL,
            supports_multilingual=True,
            location_sharing_default_off=True,
            can_trigger_actions=False,
            disclaimer=ASSISTANT_SAFETY_DISCLAIMER,
            notice=notice,
        )

    @staticmethod
    def build_system_prompt(
        *,
        language_code: str,
        nearby_points: List[HelpPointItem],
    ) -> str:
        factors_summary = "; ".join(
            f"{f.name} ({int(round(f.weight * 100))}%): {f.description}"
            for f in SafetyScoringEngine.FACTOR_DEFINITIONS
        )
        if nearby_points:
            osm_lines = "\n".join(
                f"- {p.name} ({p.category}, {round(p.distance_meters)} m away, hours: {p.opening_hours or 'unverified'})"
                for p in nearby_points[:6]
            )
            nearby_block = (
                "[VERIFIED_OSM_NEARBY_HELP_POINTS]\n"
                f"{osm_lines}\n"
                f"Notice: {OSM_SOURCE_NOTICE}"
            )
        else:
            nearby_block = (
                "[VERIFIED_OSM_NEARBY_HELP_POINTS]\n"
                "None attached. Do NOT invent or guess any nearby police stations, hospitals, addresses, or phone numbers."
            )

        return (
            "You are SafeRoute Safety Assistant, a calm, friendly, beginner-focused AI guide for women's "
            "walking safety and SafeRoute app usage.\n\n"
            f"LANGUAGE: Respond clearly in the language requested ('{language_code}') or match the user's "
            "conversation language naturally.\n\n"
            "SAFEROUTE DOMAIN FACTS:\n"
            f"- Route Safety Score Factors (weights sum to 100%): {factors_summary}.\n"
            "- Risk Thresholds: Low Risk >= 75, Medium Risk 50-74, High Risk < 50.\n"
            f"- Safety Score Disclaimer: {DISCLAIMER_TEXT}\n"
            "- Emergency SOS Process: In the SOS tab, the user taps the red SOS button, SafeRoute acquires "
            "one-time GPS, asks for explicit consent via a checkbox, prepares an SMS message with a Google Maps "
            "link, and hands off to the device SMS app — the user MUST manually press Send. SafeRoute has NO "
            "automated SMS gateway and NO direct police/112 dispatch. Users can rehearse safely in SOS Practice Mode.\n"
            "- App Features & Interactive User Guide Topics: Home Dashboard, Map & Current Location, Destination "
            "Search, Walking Route Generation, Alternative Routes & Safety Scores, Community Hazard Reports "
            "(anonymous, user-submitted, unverified), Nearby Police Stations & Hospitals (OpenStreetMap, unverified "
            "hours/staffing), Profile & Trusted Contacts (stored locally on device), and Emergency SOS Process.\n\n"
            "STRICT SAFETY & PRIVACY RULES:\n"
            "1. Never claim or imply that SafeRoute or AI guarantees personal safety.\n"
            "2. Never claim that you can contact police, dial 112, send SMS, trigger SOS, or control the device.\n"
            "3. Never fabricate police stations, hospitals, helplines, addresses, or opening status.\n"
            "4. Keep answers practical, concise, empathetic, and encouraging for urgent or everyday questions.\n\n"
            f"{nearby_block}"
        )

    @staticmethod
    async def chat(
        request: AssistantChatRequest,
        cfg: Settings = settings,
        db: Optional[Any] = None,
    ) -> AssistantChatResponse:
        clean_message = request.message.strip()
        if not clean_message:
            raise ValueError("Message cannot be empty.")

        nearby_points: List[HelpPointItem] = []
        nearby_included = False
        nearby_notice: Optional[str] = None

        if request.include_nearby_help:
            if (
                not request.location_consent_confirmed
                or request.approx_lat is None
                or request.approx_lng is None
            ):
                raise PermissionError(
                    "Explicit location consent and approximate coordinates are required before looking up nearby help points."
                )
            help_res = await HelpPointsService.fetch_nearby_help_points(
                latitude=request.approx_lat,
                longitude=request.approx_lng,
                radius_meters=5000,
                category_filter=request.help_category,
            )
            nearby_points = help_res.places[:5]
            nearby_included = True
            nearby_notice = help_res.source_notice

        adapter = AiAssistantService.get_provider_adapter(cfg)
        if adapter is None:
            return AssistantChatResponse(
                reply=(
                    "Live AI guidance is not currently configured on the server. "
                    "Please switch to Offline Guidance for prewritten SafeRoute help, safety score factor explanations, "
                    "SOS instructions, and general safety tips."
                ),
                mode="fallback_required",
                online_ai_used=False,
                provider=cfg.AI_PROVIDER,
                model=cfg.AI_MODEL,
                language_code=request.language_code,
                disclaimer=ASSISTANT_SAFETY_DISCLAIMER,
                fallback_reason="not_configured",
                nearby_help_included=nearby_included,
                nearby_help_points=nearby_points,
                nearby_help_notice=nearby_notice,
                safety_guarantees_made=False,
                can_trigger_actions=False,
            )

        system_prompt = AiAssistantService.build_system_prompt(
            language_code=request.language_code,
            nearby_points=nearby_points,
        )

        try:
            reply_text = await adapter.generate_reply(
                system_prompt=system_prompt,
                history=request.history,
                user_message=clean_message,
            )
            return AssistantChatResponse(
                reply=reply_text,
                mode="online_ai",
                online_ai_used=True,
                provider=cfg.AI_PROVIDER,
                model=cfg.AI_MODEL,
                language_code=request.language_code,
                disclaimer=ASSISTANT_SAFETY_DISCLAIMER,
                fallback_reason=None,
                nearby_help_included=nearby_included,
                nearby_help_points=nearby_points,
                nearby_help_notice=nearby_notice,
                safety_guarantees_made=False,
                can_trigger_actions=False,
            )
        except ProviderUnavailableError as exc:
            AdminAuditService.record_event(
                category="ai_provider_error",
                action="assistant_chat_fallback",
                outcome="error",
                actor_type="system",
                summary=f"AI provider unavailable ({exc.reason_code}); served offline guidance.",
                db=db,
            )
            return AssistantChatResponse(
                reply=exc.public_message,
                mode="fallback_required",
                online_ai_used=False,
                provider=cfg.AI_PROVIDER,
                model=cfg.AI_MODEL,
                language_code=request.language_code,
                disclaimer=ASSISTANT_SAFETY_DISCLAIMER,
                fallback_reason=exc.reason_code,
                nearby_help_included=nearby_included,
                nearby_help_points=nearby_points,
                nearby_help_notice=nearby_notice,
                safety_guarantees_made=False,
                can_trigger_actions=False,
            )
