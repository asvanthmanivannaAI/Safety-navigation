"""
Core configuration and settings for SafeRoute
"""
from pydantic import BaseModel
import os
from dotenv import load_dotenv

load_dotenv()

class Settings(BaseModel):
    PROJECT_NAME: str = os.getenv("PROJECT_NAME", "SafeRoute API")
    API_V1_STR: str = os.getenv("API_V1_STR", "/api/v1")
    BACKEND_CORS_ORIGINS: list[str] = ["*"]
    HOST: str = os.getenv("HOST", "0.0.0.0")
    PORT: int = int(os.getenv("PORT", "8000"))
    ENVIRONMENT: str = os.getenv("ENVIRONMENT", "development")
    MODERATOR_KEY: str = os.getenv("SAFEROUTE_MODERATOR_KEY", "saferoute-mod-demo")
    OVERPASS_URL: str = os.getenv("SAFEROUTE_OVERPASS_URL", "https://overpass-api.de/api/interpreter")

    # Stage 3 - AI Safety Assistant (Backend-Only Credentials & Configurable Adapter)
    AI_PROVIDER: str = os.getenv("SAFEROUTE_AI_PROVIDER", "gemini").strip().lower()
    AI_MODEL: str = os.getenv("SAFEROUTE_AI_MODEL", "gemini-2.5-flash").strip()
    AI_API_KEY: str = os.getenv("SAFEROUTE_AI_API_KEY", "").strip()
    AI_GEMINI_BASE_URL: str = (
        os.getenv(
            "SAFEROUTE_AI_GEMINI_BASE_URL",
            "https://generativelanguage.googleapis.com/v1beta",
        )
        .strip()
        .rstrip("/")
    )
    AI_OPENAI_BASE_URL: str = os.getenv("SAFEROUTE_AI_OPENAI_BASE_URL", "").strip().rstrip("/")
    AI_TIMEOUT_SECONDS: float = float(os.getenv("SAFEROUTE_AI_TIMEOUT_SECONDS", "12"))
    AI_MAX_OUTPUT_TOKENS: int = int(os.getenv("SAFEROUTE_AI_MAX_OUTPUT_TOKENS", "512"))

    def is_ai_configured(self) -> bool:
        key = self.AI_API_KEY.strip()
        if not key:
            return False
        lowered = key.lower()
        if lowered.startswith(("replace-with", "your-", "<your", "paste-")):
            return False
        if self.AI_PROVIDER == "openai_compatible" and not self.AI_OPENAI_BASE_URL.strip():
            return False
        return bool(self.AI_MODEL.strip())

settings = Settings()
