"""
Security utilities for SafeRoute:
- PBKDF2-SHA256 password hashing with per-user random salt
- HMAC-SHA256 JWT token creation and verification
- Thread-safe in-memory sliding-window rate limiter
"""
import base64
import hashlib
import hmac
import json
import secrets
import threading
import time
from collections import deque
from typing import Any, Optional


_PBKDF2_ITERATIONS = 200_000


def _b64url_encode(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).rstrip(b"=").decode("ascii")


def _b64url_decode(data: str) -> bytes:
    padding = "=" * (-len(data) % 4)
    return base64.urlsafe_b64decode(data + padding)


def hash_password(password: str) -> str:
    """Hashes a plaintext password using PBKDF2-HMAC-SHA256 with a 16-byte salt."""
    salt = secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac(
        "sha256",
        password.encode("utf-8"),
        salt,
        _PBKDF2_ITERATIONS,
    )
    return f"pbkdf2_sha256${_PBKDF2_ITERATIONS}${_b64url_encode(salt)}${_b64url_encode(digest)}"


def verify_password(password: str, stored_hash: str) -> bool:
    """Verifies a plaintext password against a stored PBKDF2-SHA256 hash."""
    try:
        scheme, iter_str, salt_b64, hash_b64 = stored_hash.split("$", 3)
        if scheme != "pbkdf2_sha256":
            return False
        iterations = int(iter_str)
        salt = _b64url_decode(salt_b64)
        expected = _b64url_decode(hash_b64)
        actual = hashlib.pbkdf2_hmac(
            "sha256",
            password.encode("utf-8"),
            salt,
            iterations,
        )
        return hmac.compare_digest(actual, expected)
    except Exception:
        return False


def create_access_token(
    subject: str,
    secret_key: str,
    expires_minutes: int = 10080,
    extra_claims: Optional[dict[str, Any]] = None,
) -> str:
    """Creates an HS256 JWT token for the given subject (user_id)."""
    now = int(time.time())
    header = {"alg": "HS256", "typ": "JWT"}
    payload: dict[str, Any] = {
        "sub": subject,
        "iat": now,
        "exp": now + max(1, expires_minutes) * 60,
    }
    if extra_claims:
        payload.update(extra_claims)

    header_b64 = _b64url_encode(json.dumps(header, separators=(",", ":")).encode("utf-8"))
    payload_b64 = _b64url_encode(json.dumps(payload, separators=(",", ":")).encode("utf-8"))
    signing_input = f"{header_b64}.{payload_b64}".encode("ascii")
    sig = hmac.new(secret_key.encode("utf-8"), signing_input, hashlib.sha256).digest()
    return f"{header_b64}.{payload_b64}.{_b64url_encode(sig)}"


def decode_access_token(token: str, secret_key: str) -> Optional[dict[str, Any]]:
    """Verifies an HS256 JWT token signature and expiration; returns claims or None."""
    try:
        parts = token.split(".")
        if len(parts) != 3:
            return None
        header_b64, payload_b64, sig_b64 = parts
        signing_input = f"{header_b64}.{payload_b64}".encode("ascii")
        expected_sig = hmac.new(
            secret_key.encode("utf-8"), signing_input, hashlib.sha256
        ).digest()
        actual_sig = _b64url_decode(sig_b64)
        if not hmac.compare_digest(actual_sig, expected_sig):
            return None
        payload = json.loads(_b64url_decode(payload_b64).decode("utf-8"))
        if not isinstance(payload, dict):
            return None
        exp = payload.get("exp")
        if not isinstance(exp, (int, float)) or int(time.time()) >= int(exp):
            return None
        if not payload.get("sub"):
            return None
        return payload
    except Exception:
        return None


def verify_secret_token(
    provided: Optional[str],
    expected: Optional[str],
    *,
    reject_weak: bool = False,
) -> bool:
    """Constant-time verification for admin and moderator secrets."""
    provided_clean = (provided or "").strip()
    expected_clean = (expected or "").strip()
    if not provided_clean or not expected_clean:
        return False
    if reject_weak and len(expected_clean) < 16:
        return False
    return hmac.compare_digest(
        provided_clean.encode("utf-8"),
        expected_clean.encode("utf-8"),
    )


def generate_six_digit_code() -> str:
    """Generate a cryptographically random 6-digit numeric code."""
    return f"{secrets.randbelow(1_000_000):06d}"


def hash_action_token(
    code: str,
    *,
    purpose: str,
    user_id: str,
    secret_key: str,
) -> str:
    """Hash a short-lived verification/reset code using HMAC-SHA256."""
    normalized = (code or "").strip()
    message = f"{purpose}:{user_id}:{normalized}".encode("utf-8")
    return hmac.new(secret_key.encode("utf-8"), message, hashlib.sha256).hexdigest()


def verify_action_token_hash(
    code: str,
    expected_hash: str,
    *,
    purpose: str,
    user_id: str,
    secret_key: str,
) -> bool:
    """Constant-time verification of a hashed verification/reset code."""
    candidate = hash_action_token(
        code,
        purpose=purpose,
        user_id=user_id,
        secret_key=secret_key,
    )
    return hmac.compare_digest(candidate.encode("ascii"), expected_hash.encode("ascii"))


class InMemoryRateLimiter:
    """Sliding-window per-client rate limiter (requests per 60 seconds)."""

    def __init__(self, max_requests_per_minute: int = 120) -> None:
        self.max_requests = max(1, max_requests_per_minute)
        self._buckets: dict[str, deque[float]] = {}
        self._lock = threading.Lock()

    def check_and_record(self, client_key: str) -> tuple[bool, int]:
        """Returns (allowed, retry_after_seconds)."""
        now = time.monotonic()
        cutoff = now - 60.0
        with self._lock:
            bucket = self._buckets.setdefault(client_key, deque())
            while bucket and bucket[0] <= cutoff:
                bucket.popleft()
            if len(bucket) >= self.max_requests:
                retry_after = max(1, int(60.0 - (now - bucket[0])) + 1)
                return False, retry_after
            bucket.append(now)
            return True, 0
