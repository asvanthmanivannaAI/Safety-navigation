"""
Backend Unit & Integration Tests for Phase 2 Stage 3 – AI Safety Assistant.
Uses mocked provider HTTP responses so no live Gemini key or internet access is required.
"""
import json
import httpx
import pytest
from fastapi.testclient import TestClient

from app.core.config import settings
from app.main import app
from app.schemas.help_point import HelpPointItem, NearbyHelpPointsResponse
from app.services.help_points_service import HelpPointsService, OSM_SOURCE_NOTICE

client = TestClient(app)


class _DummyResponse:
    def __init__(self, status_code: int, json_data=None):
        self.status_code = status_code
        self._json_data = json_data

    def json(self):
        if isinstance(self._json_data, Exception):
            raise self._json_data
        return self._json_data


@pytest.fixture(autouse=True)
def reset_ai_settings(monkeypatch):
    monkeypatch.setattr(settings, "AI_PROVIDER", "gemini")
    monkeypatch.setattr(settings, "AI_MODEL", "gemini-2.5-flash")
    monkeypatch.setattr(settings, "AI_API_KEY", "")
    monkeypatch.setattr(
        settings,
        "AI_GEMINI_BASE_URL",
        "https://generativelanguage.googleapis.com/v1beta",
    )
    monkeypatch.setattr(settings, "AI_OPENAI_BASE_URL", "")
    monkeypatch.setattr(settings, "AI_TIMEOUT_SECONDS", 12.0)
    monkeypatch.setattr(settings, "AI_MAX_OUTPUT_TOKENS", 512)


def test_assistant_status_unconfigured_and_configured(monkeypatch):
    """Status reports availability accurately and never leaks API credentials."""
    resp = client.get("/api/v1/assistant/status")
    assert resp.status_code == 200
    data = resp.json()
    assert data["status"] == "offline_fallback_only"
    assert data["online_ai_configured"] is False
    assert data["provider"] == "gemini"
    assert data["model"] == "gemini-2.5-flash"
    assert data["location_sharing_default_off"] is True
    assert data["can_trigger_actions"] is False

    # Placeholder value must still be treated as unconfigured
    monkeypatch.setattr(settings, "AI_API_KEY", "replace-with-your-gemini-key")
    assert settings.is_ai_configured() is False

    fake_secret = "AIzaSyMockedSecretDoNotExpose123"
    monkeypatch.setattr(settings, "AI_API_KEY", fake_secret)
    configured_resp = client.get("/api/v1/assistant/status")
    assert configured_resp.status_code == 200
    configured_data = configured_resp.json()
    assert configured_data["status"] == "online_ready"
    assert configured_data["online_ai_configured"] is True
    assert fake_secret not in configured_resp.text


def test_chat_unconfigured_returns_safe_fallback_response():
    """Missing AI key returns a clear fallback_required payload for Flutter offline mode."""
    resp = client.post(
        "/api/v1/assistant/chat",
        json={"message": "How do safety scores work?"},
    )
    assert resp.status_code == 200
    data = resp.json()
    assert data["mode"] == "fallback_required"
    assert data["online_ai_used"] is False
    assert data["fallback_reason"] == "not_configured"
    assert data["can_trigger_actions"] is False
    assert data["safety_guarantees_made"] is False
    assert "do not guarantee" in data["disclaimer"].lower()


def test_chat_gemini_mocked_success_grounding_and_header_auth(monkeypatch):
    """Verify Gemini adapter uses header auth, grounds prompt, and returns online_ai reply."""
    fake_secret = "AIzaSyMockedHeaderKey999"
    monkeypatch.setattr(settings, "AI_API_KEY", fake_secret)
    captured = {}

    async def mock_post(self, url, headers=None, json=None, **kwargs):
        captured["url"] = str(url)
        captured["headers"] = dict(headers or {})
        captured["json"] = json
        return _DummyResponse(
            200,
            {
                "candidates": [
                    {
                        "content": {
                            "parts": [
                                {
                                    "text": "SafeRoute scores combine 5 weighted factors for walking guidance."
                                }
                            ]
                        }
                    }
                ]
            },
        )

    monkeypatch.setattr(httpx.AsyncClient, "post", mock_post)

    resp = client.post(
        "/api/v1/assistant/chat",
        json={
            "message": "Explain safety score factors in simple Hindi",
            "language_code": "hi",
            "history": [
                {"role": "user", "content": "Hi"},
                {"role": "assistant", "content": "Hello! How can I help?"},
            ],
        },
    )
    assert resp.status_code == 200
    data = resp.json()

    assert data["mode"] == "online_ai"
    assert data["online_ai_used"] is True
    assert data["language_code"] == "hi"
    assert data["can_trigger_actions"] is False
    assert data["safety_guarantees_made"] is False
    assert fake_secret not in resp.text

    # API key sent in header, never query string
    assert "key=" not in captured["url"]
    assert captured["url"].endswith("/models/gemini-2.5-flash:generateContent")
    assert captured["headers"].get("x-goog-api-key") == fake_secret

    sys_text = captured["json"]["systemInstruction"]["parts"][0]["text"]
    assert "Street Lighting" in sys_text
    assert "Community Safety Reports" in sys_text
    assert "Nearby Emergency Services" in sys_text
    assert "112" in sys_text
    assert "manually press Send" in sys_text
    assert "'hi'" in sys_text
    assert len(captured["json"]["contents"]) == 3


def test_nearby_help_opt_in_enforced_and_gps_not_sent_to_gemini(monkeypatch):
    """Unconsented location fails closed; opted-in OSM lookup omits raw coordinates from LLM payload."""
    fake_secret = "AIzaSyPrivacyCheckKey123"
    monkeypatch.setattr(settings, "AI_API_KEY", fake_secret)

    # 1. Missing consent must fail with 400
    no_consent = client.post(
        "/api/v1/assistant/chat",
        json={
            "message": "Nearest police station?",
            "include_nearby_help": True,
            "location_consent_confirmed": False,
            "approx_lat": 12.9716,
            "approx_lng": 77.5946,
        },
    )
    assert no_consent.status_code == 400

    # 2. Consented OSM lookup returns real places while withholding coordinates from Gemini
    async def mock_fetch_help(*args, **kwargs):
        return NearbyHelpPointsResponse(
            places=[
                HelpPointItem(
                    osm_id="node/101",
                    name="Cubbon Park Police Station",
                    category="Police Station",
                    latitude=12.9750,
                    longitude=77.5990,
                    distance_meters=520.0,
                    location_text="Kasturba Road",
                    opening_hours="24/7",
                ),
                HelpPointItem(
                    osm_id="node/102",
                    name="St. Martha Hospital",
                    category="Hospital",
                    latitude=12.9725,
                    longitude=77.5880,
                    distance_meters=680.0,
                    location_text="Nrupathunga Road",
                ),
            ],
            total_count=2,
            radius_meters=5000.0,
            data_available=True,
            source_notice=OSM_SOURCE_NOTICE,
        )

    captured_payload = {}

    async def mock_post(self, url, headers=None, json=None, **kwargs):
        captured_payload["body"] = json
        return _DummyResponse(
            200,
            {
                "candidates": [
                    {
                        "content": {
                            "parts": [
                                {"text": "Here are nearby OpenStreetMap places listed below."}
                            ]
                        }
                    }
                ]
            },
        )

    monkeypatch.setattr(HelpPointsService, "fetch_nearby_help_points", mock_fetch_help)
    monkeypatch.setattr(httpx.AsyncClient, "post", mock_post)

    resp = client.post(
        "/api/v1/assistant/chat",
        json={
            "message": "Which police stations or hospitals are nearby?",
            "include_nearby_help": True,
            "location_consent_confirmed": True,
            "approx_lat": 12.9716,
            "approx_lng": 77.5946,
        },
    )
    assert resp.status_code == 200
    data = resp.json()
    assert data["nearby_help_included"] is True
    assert len(data["nearby_help_points"]) == 2
    assert "OpenStreetMap" in data["nearby_help_notice"]

    serialized_llm_payload = json.dumps(captured_payload["body"])
    assert "Cubbon Park Police Station" in serialized_llm_payload
    assert "12.9716" not in serialized_llm_payload
    assert "77.5946" not in serialized_llm_payload


@pytest.mark.parametrize(
    ("exc_or_status", "expected_reason"),
    [
        (httpx.ReadTimeout("timeout"), "provider_timeout"),
        (429, "provider_rate_limited"),
        (403, "provider_auth_error"),
        (404, "provider_error"),
        (502, "provider_error"),
    ],
)
def test_provider_errors_degrade_safely_without_leaking_key(
    monkeypatch, exc_or_status, expected_reason
):
    """Timeouts and upstream errors trigger fallback_required cleanly without leaking secrets."""
    fake_secret = "AIzaSyTopSecretLeakCheck"
    monkeypatch.setattr(settings, "AI_API_KEY", fake_secret)

    async def mock_post(self, url, headers=None, json=None, **kwargs):
        if isinstance(exc_or_status, Exception):
            raise exc_or_status
        return _DummyResponse(exc_or_status, {"error": {"message": f"Denied {fake_secret}"}})

    monkeypatch.setattr(httpx.AsyncClient, "post", mock_post)

    resp = client.post(
        "/api/v1/assistant/chat",
        json={"message": "What should I do if a street feels unsafe?"},
    )
    assert resp.status_code == 200
    data = resp.json()
    assert data["mode"] == "fallback_required"
    assert data["online_ai_used"] is False
    assert data["fallback_reason"] == expected_reason
    assert fake_secret not in resp.text


def test_configurable_openai_compatible_adapter(monkeypatch):
    """Verify future alternative provider adapter works via config without code changes."""
    fake_secret = "sk-mock-alt-key"
    monkeypatch.setattr(settings, "AI_PROVIDER", "openai_compatible")
    monkeypatch.setattr(settings, "AI_MODEL", "llama-3.3-70b-versatile")
    monkeypatch.setattr(settings, "AI_API_KEY", fake_secret)
    monkeypatch.setattr(settings, "AI_OPENAI_BASE_URL", "https://api.example-llm.test/v1")

    captured = {}

    async def mock_post(self, url, headers=None, json=None, **kwargs):
        captured["url"] = str(url)
        captured["headers"] = dict(headers or {})
        return _DummyResponse(
            200,
            {"choices": [{"message": {"content": "Open SOS tab and follow consent steps."}}]},
        )

    monkeypatch.setattr(httpx.AsyncClient, "post", mock_post)

    resp = client.post("/api/v1/assistant/chat", json={"message": "How do I use SOS?"})
    assert resp.status_code == 200
    data = resp.json()
    assert data["mode"] == "online_ai"
    assert data["provider"] == "openai_compatible"
    assert captured["url"] == "https://api.example-llm.test/v1/chat/completions"
    assert captured["headers"].get("Authorization") == f"Bearer {fake_secret}"


def test_chat_input_validation_bounds():
    """Verify whitespace/empty and oversized inputs are rejected safely."""
    empty_resp = client.post("/api/v1/assistant/chat", json={"message": "   "})
    assert empty_resp.status_code == 422

    too_long = client.post("/api/v1/assistant/chat", json={"message": "x" * 601})
    assert too_long.status_code == 422

    too_much_history = client.post(
        "/api/v1/assistant/chat",
        json={
            "message": "Hello",
            "history": [{"role": "user", "content": "hi"}] * 9,
        },
    )
    assert too_much_history.status_code == 422
