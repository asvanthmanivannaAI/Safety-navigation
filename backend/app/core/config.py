"""
Core configuration and settings for SafeRoute
"""
from pydantic import BaseModel
import os
from typing import Optional
from dotenv import load_dotenv

load_dotenv()

def _parse_cors_origins() -> list[str]:
    raw = (os.getenv("SAFEROUTE_CORS_ORIGINS") or os.getenv("BACKEND_CORS_ORIGINS") or "").strip()
    if not raw:
        env = os.getenv("ENVIRONMENT", "development").strip().lower()
        if env == "production":
            return ["http://localhost", "http://127.0.0.1"]
        return ["*"]
    if raw.startswith("["):
        import json
        try:
            parsed = json.loads(raw)
            if isinstance(parsed, list):
                return [str(o).strip() for o in parsed if str(o).strip()]
        except Exception:
            pass
    return [origin.strip() for origin in raw.split(",") if origin.strip()]


class Settings(BaseModel):
    PROJECT_NAME: str = os.getenv("PROJECT_NAME", "SafeRoute API")
    API_V1_STR: str = os.getenv("API_V1_STR", "/api/v1")
    BACKEND_CORS_ORIGINS: list[str] = _parse_cors_origins()
    HOST: str = os.getenv("HOST", "0.0.0.0")
    PORT: int = int(os.getenv("PORT", "8000"))
    ENVIRONMENT: str = os.getenv("ENVIRONMENT", "development")
    MODERATOR_KEY: str = os.getenv("SAFEROUTE_MODERATOR_KEY", "saferoute-mod-demo")
    OVERPASS_URL: str = os.getenv("SAFEROUTE_OVERPASS_URL", "https://overpass-api.de/api/interpreter")
    DATABASE_URL: Optional[str] = (os.getenv("DATABASE_URL") or "").strip() or None
    SEED_DEMO_REPORTS: bool = os.getenv("SAFEROUTE_SEED_DEMO_REPORTS", "true").strip().lower() in ("1", "true", "yes")
    AUTH_SECRET_KEY: str = os.getenv("SAFEROUTE_AUTH_SECRET_KEY", "saferoute-dev-jwt-secret-change-in-prod")
    AUTH_TOKEN_EXPIRE_MINUTES: int = int(os.getenv("SAFEROUTE_AUTH_EXPIRE_MINUTES", "10080"))
    RATE_LIMIT_REQUESTS_PER_MINUTE: int = int(os.getenv("SAFEROUTE_RATE_LIMIT_RPM", "120"))
    ADMIN_API_KEY: str = os.getenv("SAFEROUTE_ADMIN_KEY", "").strip()

    # Stage 3 - AI Safety Assistant (Backend-Only Credentials & Configurable Adapter)
    AI_PROVIDER: str = os.getenv("SAFEROUTE_AI_PROVIDER", "gemini").strip().lower()
    AI_MODEL: str = os.getenv("SAFEROUTE_AI_MODEL", "gemini-3.5-flash-lite").strip()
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

    # Transactional Email (Brevo HTTPS API)
    EMAIL_PROVIDER: str = os.getenv("SAFEROUTE_EMAIL_PROVIDER", "disabled").strip().lower()
    EMAIL_API_KEY: str = os.getenv("SAFEROUTE_EMAIL_API_KEY", "").strip()
    EMAIL_FROM: str = os.getenv("SAFEROUTE_EMAIL_FROM", "").strip()
    EMAIL_FROM_NAME: str = os.getenv("SAFEROUTE_EMAIL_FROM_NAME", "SafeRoute").strip() or "SafeRoute"
    EMAIL_TIMEOUT_SECONDS: float = float(os.getenv("SAFEROUTE_EMAIL_TIMEOUT_SECONDS", "10"))

    def is_email_configured(self) -> bool:
        if self.EMAIL_PROVIDER != "brevo":
            return False
        key = self.EMAIL_API_KEY.strip()
        if not key:
            return False
        lowered = key.lower()
        if lowered.startswith(("replace-with", "your-", "<your", "paste-")):
            return False
        sender = self.EMAIL_FROM.strip()
        return bool(sender and "@" in sender)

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

    @property
    def sqlalchemy_database_url(self) -> Optional[str]:
        raw = (self.DATABASE_URL or "").strip()
        if not raw:
            return None
        if raw.startswith("postgres://"):
            return "postgresql+psycopg://" + raw[len("postgres://"):]
        if raw.startswith("postgresql://"):
            return "postgresql+psycopg://" + raw[len("postgresql://"):]
        return raw

    def is_database_configured(self) -> bool:
        return bool(self.sqlalchemy_database_url)

    def is_production(self) -> bool:
        return self.ENVIRONMENT.strip().lower() == "production"

    @staticmethod
    def is_weak_or_default_secret(value: Optional[str]) -> bool:
        cleaned = (value or "").strip()
        if len(cleaned) < 16:
            return True
        lowered = cleaned.lower()
        if lowered.startswith(("replace-with", "your-", "<your", "paste-")):
            return True
        if lowered in {
            "saferoute-mod-demo",
            "saferoute-dev-jwt-secret-change-in-prod",
            "changeme",
            "secret",
            "admin",
            "password",
        }:
            return True
        return False

    def is_admin_configured(self) -> bool:
        return not self.is_weak_or_default_secret(self.ADMIN_API_KEY)

    def validate_production_secrets(self) -> None:
        if not self.is_production():
            return
        if self.is_weak_or_default_secret(self.AUTH_SECRET_KEY):
            raise RuntimeError("SAFEROUTE_AUTH_SECRET_KEY must be set to a strong secret in production.")
        if self.is_weak_or_default_secret(self.MODERATOR_KEY):
            raise RuntimeError("SAFEROUTE_MODERATOR_KEY must be set to a strong secret in production.")
        if not self.is_admin_configured():
            raise RuntimeError("SAFEROUTE_ADMIN_KEY must be set to a strong secret in production.")
        if self.EMAIL_PROVIDER != "brevo":
            raise RuntimeError("SAFEROUTE_EMAIL_PROVIDER must be set to 'brevo' in production.")
        key = self.EMAIL_API_KEY.strip()
        if not key or key.lower().startswith(("replace-with", "your-", "<your", "paste-")):
            raise RuntimeError("SAFEROUTE_EMAIL_API_KEY must be set to a valid key in production.")
        sender = self.EMAIL_FROM.strip()
        if not sender or "@" not in sender:
            raise RuntimeError("SAFEROUTE_EMAIL_FROM must be set to a valid sender email address in production.")

settings = Settings()
