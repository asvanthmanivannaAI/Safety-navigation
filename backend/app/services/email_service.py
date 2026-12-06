"""
Transactional email delivery service for SafeRoute (Brevo HTTPS API).
"""
from __future__ import annotations

import html
import logging
from dataclasses import dataclass
from typing import Optional

import httpx

from app.core.config import settings

logger = logging.getLogger(__name__)

BREVO_SEND_URL = "https://api.brevo.com/v3/smtp/email"


@dataclass(frozen=True)
class EmailDeliveryResult:
    """Outcome of a transactional email delivery attempt."""

    sent: bool
    provider: str
    error_code: Optional[str] = None


class EmailService:
    """Sends transactional verification and password-reset emails via Brevo."""

    @classmethod
    def send_verification_code(
        cls,
        *,
        to_email: str,
        full_name: str,
        code: str,
        expires_minutes: int = 30,
    ) -> EmailDeliveryResult:
        safe_name = html.escape(full_name.strip() or "there")
        safe_code = html.escape(code)
        subject = "Verify your SafeRoute account"
        html_content = (
            f"<p>Hi {safe_name},</p>"
            f"<p>Use this 6-digit verification code to activate your SafeRoute account:</p>"
            f"<p style=\"font-size:24px;font-weight:bold;letter-spacing:4px;\">{safe_code}</p>"
            f"<p>This code expires in {expires_minutes} minutes. "
            f"If you did not create a SafeRoute account, you can ignore this email.</p>"
        )
        text_content = (
            f"Hi {full_name.strip() or 'there'},\n\n"
            f"Use this 6-digit verification code to activate your SafeRoute account: {code}\n\n"
            f"This code expires in {expires_minutes} minutes.\n"
            "If you did not create a SafeRoute account, you can ignore this email."
        )
        return cls._send_email(
            to_email=to_email,
            to_name=full_name.strip() or to_email,
            subject=subject,
            html_content=html_content,
            text_content=text_content,
        )

    @classmethod
    def send_password_reset_code(
        cls,
        *,
        to_email: str,
        full_name: str,
        code: str,
        expires_minutes: int = 15,
    ) -> EmailDeliveryResult:
        safe_name = html.escape(full_name.strip() or "there")
        safe_code = html.escape(code)
        subject = "Reset your SafeRoute password"
        html_content = (
            f"<p>Hi {safe_name},</p>"
            f"<p>Use this 6-digit code to reset your SafeRoute password:</p>"
            f"<p style=\"font-size:24px;font-weight:bold;letter-spacing:4px;\">{safe_code}</p>"
            f"<p>This code expires in {expires_minutes} minutes. "
            f"If you did not request a password reset, you can ignore this email.</p>"
        )
        text_content = (
            f"Hi {full_name.strip() or 'there'},\n\n"
            f"Use this 6-digit code to reset your SafeRoute password: {code}\n\n"
            f"This code expires in {expires_minutes} minutes.\n"
            "If you did not request a password reset, you can ignore this email."
        )
        return cls._send_email(
            to_email=to_email,
            to_name=full_name.strip() or to_email,
            subject=subject,
            html_content=html_content,
            text_content=text_content,
        )

    @classmethod
    def _send_email(
        cls,
        *,
        to_email: str,
        to_name: str,
        subject: str,
        html_content: str,
        text_content: str,
    ) -> EmailDeliveryResult:
        provider = (settings.EMAIL_PROVIDER or "disabled").strip().lower()
        if provider in ("", "disabled", "none", "off"):
            return EmailDeliveryResult(
                sent=False,
                provider="disabled",
                error_code="email_disabled",
            )

        if provider != "brevo":
            logger.warning("Email delivery skipped due to unsupported provider=%s", provider)
            return EmailDeliveryResult(
                sent=False,
                provider=provider,
                error_code="unsupported_provider",
            )

        if not settings.is_email_configured():
            logger.warning("Email delivery skipped because Brevo settings are incomplete")
            return EmailDeliveryResult(
                sent=False,
                provider="brevo",
                error_code="email_not_configured",
            )

        payload = {
            "sender": {
                "name": settings.EMAIL_FROM_NAME,
                "email": settings.EMAIL_FROM,
            },
            "to": [
                {
                    "email": to_email,
                    "name": to_name,
                }
            ],
            "subject": subject,
            "htmlContent": html_content,
            "textContent": text_content,
        }
        headers = {
            "api-key": settings.EMAIL_API_KEY,
            "accept": "application/json",
            "content-type": "application/json",
        }

        try:
            with httpx.Client(timeout=settings.EMAIL_TIMEOUT_SECONDS) as client:
                response = client.post(BREVO_SEND_URL, json=payload, headers=headers)
        except httpx.HTTPError as exc:
            logger.warning("Brevo email request failed error=%s", type(exc).__name__)
            return EmailDeliveryResult(
                sent=False,
                provider="brevo",
                error_code="delivery_failed",
            )

        if response.status_code in (200, 201, 202):
            return EmailDeliveryResult(sent=True, provider="brevo")

        logger.warning("Brevo email delivery rejected status=%s", response.status_code)
        return EmailDeliveryResult(
            sent=False,
            provider="brevo",
            error_code=f"http_{response.status_code}",
        )
