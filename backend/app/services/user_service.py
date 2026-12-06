"""
User Authentication, Profile, Emergency Contacts, Preferences, and
Consent-Gated Route History Service with SQLAlchemy persistence and
in-memory fallback when DATABASE_URL is not configured.
"""
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
import logging
from typing import Dict, List, Optional
import uuid

from fastapi import BackgroundTasks
from sqlalchemy import select, delete, update
from sqlalchemy.orm import Session

from app.core.config import settings
from app.db.session import SessionLocal
from app.core.security import (
    create_access_token,
    decode_access_token,
    generate_six_digit_code,
    hash_action_token,
    hash_password,
    verify_action_token_hash,
    verify_password,
)
from app.models.user_data import (
    AuthActionTokenRecord,
    EmergencyContactRecord,
    RouteSafetyHistoryRecord,
    User,
    UserPreferenceRecord,
    UserProfile,
)
from app.schemas.auth import (
    AuthResponse,
    EmergencyContactResponseItem,
    EmergencyContactsSyncRequest,
    ForgotPasswordRequest,
    GenericAuthMessageResponse,
    LoginRequest,
    PreferencesModel,
    PreferencesUpdateRequest,
    ProfileUpdateRequest,
    RegisterRequest,
    ResendVerificationRequest,
    ResetPasswordRequest,
    RouteHistoryCreateRequest,
    RouteHistoryItem,
    UserDataSnapshotResponse,
    UserSummary,
    VerifyEmailRequest,
)
from app.services.email_service import EmailService


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


def _ensure_utc(dt: datetime) -> datetime:
    return dt.replace(tzinfo=timezone.utc) if dt.tzinfo is None else dt


class _InMemoryUserStore:
    def __init__(self) -> None:
        self.users_by_id: Dict[str, dict] = {}
        self.user_ids_by_email: Dict[str, str] = {}
        self.profiles: Dict[str, dict] = {}
        self.preferences: Dict[str, dict] = {}
        self.contacts: Dict[str, List[dict]] = {}
        self.route_history: Dict[str, List[dict]] = {}
        self.action_tokens: List[dict] = []

    def clear(self) -> None:
        self.users_by_id.clear()
        self.user_ids_by_email.clear()
        self.profiles.clear()
        self.preferences.clear()
        self.contacts.clear()
        self.route_history.clear()
        self.action_tokens.clear()


_memory_store = _InMemoryUserStore()

EMAIL_VERIFY_PURPOSE = "email_verify"
PASSWORD_RESET_PURPOSE = "password_reset"
EMAIL_VERIFY_TTL_MINUTES = 30
PASSWORD_RESET_TTL_MINUTES = 15
RESEND_COOLDOWN_SECONDS = 60
MAX_TOKEN_ATTEMPTS = 5


class EmailNotVerifiedError(PermissionError):
    """Raised when an unverified account attempts password login."""


class RateCooldownError(Exception):
    """Raised when a verification/reset resend is requested within cooldown."""


logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class PendingAuthEmailJob:
    """Deferred transactional email job scheduled after token commit."""

    token_id: str
    purpose: str
    to_email: str
    full_name: str
    code: str
    expires_minutes: int
    use_memory_store: bool = False


def _normalize_email(email: str) -> str:
    return (email or "").strip().lower()


def _validate_six_digit_code(code: str) -> str:
    cleaned = (code or "").strip()
    if len(cleaned) != 6 or not cleaned.isdigit():
        raise ValueError("Code must be a 6-digit number.")
    return cleaned


class UserService:
    """Manages user accounts, JWT issuance, profiles, contacts, and route history."""

    @staticmethod
    def clear_in_memory() -> None:
        _memory_store.clear()

    @staticmethod
    def register(request: RegisterRequest, db: Optional[Session] = None) -> AuthResponse:
        now = _utcnow()
        normalized_email = _normalize_email(request.email)
        user_id = f"usr_{uuid.uuid4().hex[:12]}"
        pw_hash = hash_password(request.password)

        if db is None:
            if normalized_email in _memory_store.user_ids_by_email:
                raise ValueError("An account with this email already exists.")
            user_dict = {
                "id": user_id,
                "email": normalized_email,
                "password_hash": pw_hash,
                "full_name": request.full_name.strip(),
                "phone": request.phone.strip() if request.phone else None,
                "email_verified": False,
                "email_verified_at": None,
                "token_version": 1,
                "created_at": now,
                "updated_at": now,
            }
            _memory_store.users_by_id[user_id] = user_dict
            _memory_store.user_ids_by_email[normalized_email] = user_id
            _memory_store.profiles[user_id] = {
                "preferred_language": request.preferred_language,
                "emergency_note": None,
                "blood_group": None,
            }
            _memory_store.preferences[user_id] = {
                "avoid_dark_streets": True,
                "require_consent_before_share": True,
                "shake_shortcut_enabled": False,
                "store_route_history_consent": False,
            }
            _memory_store.contacts[user_id] = []
            _memory_store.route_history[user_id] = []
            token_id, code = UserService._issue_action_token(
                user_id=user_id,
                purpose=EMAIL_VERIFY_PURPOSE,
                ttl_minutes=EMAIL_VERIFY_TTL_MINUTES,
                now=now,
                db=None,
            )
            delivery = EmailService.send_verification_code(
                to_email=normalized_email,
                full_name=user_dict["full_name"],
                code=code,
                expires_minutes=EMAIL_VERIFY_TTL_MINUTES,
            )
            if not delivery.sent:
                UserService._discard_unsent_token(token_id, db=None)
            return AuthResponse(
                access_token=None,
                token_type="bearer",
                expires_in_seconds=0,
                verification_required=True,
                email_sent=delivery.sent,
                message=(
                    "Account created. Check your email for the 6-digit verification code."
                    if delivery.sent
                    else "Account created, but verification email could not be sent right now. Please try resending later."
                ),
                user=UserSummary(
                    id=user_id,
                    email=normalized_email,
                    full_name=user_dict["full_name"],
                    phone=user_dict["phone"],
                    preferred_language=request.preferred_language,
                    email_verified=False,
                    created_at=now,
                ),
            )

        existing = db.scalar(select(User).where(User.email == normalized_email))
        if existing is not None:
            raise ValueError("An account with this email already exists.")

        user = User(
            id=user_id,
            email=normalized_email,
            password_hash=pw_hash,
            full_name=request.full_name.strip(),
            phone=request.phone.strip() if request.phone else None,
            is_active=True,
            email_verified=False,
            email_verified_at=None,
            token_version=1,
            created_at=now,
            updated_at=now,
        )
        profile = UserProfile(
            user_id=user_id,
            preferred_language=request.preferred_language,
            updated_at=now,
        )
        prefs = UserPreferenceRecord(
            user_id=user_id,
            avoid_dark_streets=True,
            require_consent_before_share=True,
            shake_shortcut_enabled=False,
            store_route_history_consent=False,
            updated_at=now,
        )
        db.add_all([user, profile, prefs])
        token_id, code = UserService._issue_action_token(
            user_id=user_id,
            purpose=EMAIL_VERIFY_PURPOSE,
            ttl_minutes=EMAIL_VERIFY_TTL_MINUTES,
            now=now,
            db=db,
        )
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise

        delivery = EmailService.send_verification_code(
            to_email=normalized_email,
            full_name=user.full_name,
            code=code,
            expires_minutes=EMAIL_VERIFY_TTL_MINUTES,
        )
        if not delivery.sent:
            UserService._discard_unsent_token(token_id, db=db)
        return AuthResponse(
            access_token=None,
            token_type="bearer",
            expires_in_seconds=0,
            verification_required=True,
            email_sent=delivery.sent,
            message=(
                "Account created. Check your email for the 6-digit verification code."
                if delivery.sent
                else "Account created, but verification email could not be sent right now. Please try resending later."
            ),
            user=UserSummary(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                phone=user.phone,
                preferred_language=profile.preferred_language,
                email_verified=False,
                created_at=_ensure_utc(user.created_at),
            ),
        )

    @staticmethod
    def login(request: LoginRequest, db: Optional[Session] = None) -> AuthResponse:
        normalized_email = _normalize_email(request.email)
        if db is None:
            uid = _memory_store.user_ids_by_email.get(normalized_email)
            user_dict = _memory_store.users_by_id.get(uid) if uid else None
            if not user_dict or not verify_password(request.password, user_dict["password_hash"]):
                raise PermissionError("Invalid email or password.")
            if not user_dict.get("email_verified", False):
                raise EmailNotVerifiedError("Please verify your email address before signing in.")
            profile = _memory_store.profiles.get(uid, {})
            return UserService._build_auth_response(
                UserSummary(
                    id=user_dict["id"],
                    email=user_dict["email"],
                    full_name=user_dict["full_name"],
                    phone=user_dict["phone"],
                    preferred_language=profile.get("preferred_language", "en"),
                    email_verified=True,
                    created_at=user_dict["created_at"],
                ),
                token_version=int(user_dict.get("token_version", 1)),
            )

        user = db.scalar(select(User).where(User.email == normalized_email))
        if user is None or not user.is_active or not verify_password(request.password, user.password_hash):
            raise PermissionError("Invalid email or password.")
        if not user.email_verified:
            raise EmailNotVerifiedError("Please verify your email address before signing in.")

        profile = db.scalar(select(UserProfile).where(UserProfile.user_id == user.id))
        return UserService._build_auth_response(
            UserSummary(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                phone=user.phone,
                preferred_language=profile.preferred_language if profile else "en",
                email_verified=bool(user.email_verified),
                created_at=_ensure_utc(user.created_at),
            ),
            token_version=int(user.token_version or 1),
        )

    @staticmethod
    def verify_email(request: VerifyEmailRequest, db: Optional[Session] = None) -> AuthResponse:
        now = _utcnow()
        normalized_email = _normalize_email(request.email)
        code = _validate_six_digit_code(request.code)

        if db is None:
            uid = _memory_store.user_ids_by_email.get(normalized_email)
            user_dict = _memory_store.users_by_id.get(uid) if uid else None
            if not user_dict:
                raise ValueError("Invalid or expired verification code.")
            if user_dict.get("email_verified", False):
                raise ValueError("Email is already verified. Please sign in.")
            UserService._consume_action_token(
                user_id=user_dict["id"],
                purpose=EMAIL_VERIFY_PURPOSE,
                code=code,
                now=now,
                db=None,
            )
            user_dict["email_verified"] = True
            user_dict["email_verified_at"] = now
            user_dict["updated_at"] = now
            profile = _memory_store.profiles.get(uid, {})
            return UserService._build_auth_response(
                UserSummary(
                    id=user_dict["id"],
                    email=user_dict["email"],
                    full_name=user_dict["full_name"],
                    phone=user_dict["phone"],
                    preferred_language=profile.get("preferred_language", "en"),
                    email_verified=True,
                    created_at=user_dict["created_at"],
                ),
                token_version=int(user_dict.get("token_version", 1)),
            )

        user = db.scalar(select(User).where(User.email == normalized_email))
        if user is None or not user.is_active:
            raise ValueError("Invalid or expired verification code.")
        if user.email_verified:
            raise ValueError("Email is already verified. Please sign in.")

        UserService._consume_action_token(
            user_id=user.id,
            purpose=EMAIL_VERIFY_PURPOSE,
            code=code,
            now=now,
            db=db,
        )
        user.email_verified = True
        user.email_verified_at = now
        user.updated_at = now
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise

        profile = db.scalar(select(UserProfile).where(UserProfile.user_id == user.id))
        return UserService._build_auth_response(
            UserSummary(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                phone=user.phone,
                preferred_language=profile.preferred_language if profile else "en",
                email_verified=True,
                created_at=_ensure_utc(user.created_at),
            ),
            token_version=int(user.token_version or 1),
        )

    @staticmethod
    def resend_verification(
        request: ResendVerificationRequest,
        db: Optional[Session] = None,
        background_tasks: Optional[BackgroundTasks] = None,
    ) -> GenericAuthMessageResponse:
        return UserService._request_action_email(
            email=request.email,
            purpose=EMAIL_VERIFY_PURPOSE,
            ttl_minutes=EMAIL_VERIFY_TTL_MINUTES,
            generic_msg="If an unverified account exists for this email, a new verification code has been sent.",
            require_unverified=True,
            db=db,
            background_tasks=background_tasks,
        )

    @staticmethod
    def forgot_password(
        request: ForgotPasswordRequest,
        db: Optional[Session] = None,
        background_tasks: Optional[BackgroundTasks] = None,
    ) -> GenericAuthMessageResponse:
        return UserService._request_action_email(
            email=request.email,
            purpose=PASSWORD_RESET_PURPOSE,
            ttl_minutes=PASSWORD_RESET_TTL_MINUTES,
            generic_msg="If an account exists for this email, a password reset code has been sent.",
            require_unverified=False,
            db=db,
            background_tasks=background_tasks,
        )

    @staticmethod
    def _request_action_email(
        *,
        email: str,
        purpose: str,
        ttl_minutes: int,
        generic_msg: str,
        require_unverified: bool,
        db: Optional[Session],
        background_tasks: Optional[BackgroundTasks],
    ) -> GenericAuthMessageResponse:
        now = _utcnow()
        normalized_email = _normalize_email(email)

        if db is None:
            uid = _memory_store.user_ids_by_email.get(normalized_email)
            user_dict = _memory_store.users_by_id.get(uid) if uid else None
            if not user_dict:
                return GenericAuthMessageResponse(message=generic_msg)
            if require_unverified and user_dict.get("email_verified", False):
                return GenericAuthMessageResponse(message=generic_msg)
            if UserService._is_within_resend_cooldown(
                user_id=user_dict["id"],
                purpose=purpose,
                now=now,
                db=None,
            ):
                return GenericAuthMessageResponse(message=generic_msg)
            token_id, code = UserService._issue_action_token(
                user_id=user_dict["id"],
                purpose=purpose,
                ttl_minutes=ttl_minutes,
                now=now,
                db=None,
            )
            job = PendingAuthEmailJob(
                token_id=token_id,
                purpose=purpose,
                to_email=normalized_email,
                full_name=user_dict["full_name"],
                code=code,
                expires_minutes=ttl_minutes,
                use_memory_store=True,
            )
            if background_tasks is not None:
                background_tasks.add_task(UserService.execute_pending_email_job, job)
            else:
                UserService.execute_pending_email_job(job)
            return GenericAuthMessageResponse(message=generic_msg)

        user = db.scalar(select(User).where(User.email == normalized_email))
        if user is None or not user.is_active:
            return GenericAuthMessageResponse(message=generic_msg)
        if require_unverified and user.email_verified:
            return GenericAuthMessageResponse(message=generic_msg)

        if UserService._is_within_resend_cooldown(
            user_id=user.id,
            purpose=purpose,
            now=now,
            db=db,
        ):
            return GenericAuthMessageResponse(message=generic_msg)

        token_id, code = UserService._issue_action_token(
            user_id=user.id,
            purpose=purpose,
            ttl_minutes=ttl_minutes,
            now=now,
            db=db,
        )
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise

        job = PendingAuthEmailJob(
            token_id=token_id,
            purpose=purpose,
            to_email=normalized_email,
            full_name=user.full_name,
            code=code,
            expires_minutes=ttl_minutes,
            use_memory_store=False,
        )
        if background_tasks is not None:
            background_tasks.add_task(UserService.execute_pending_email_job, job)
        else:
            UserService.execute_pending_email_job(job)
        return GenericAuthMessageResponse(message=generic_msg)

    @staticmethod
    def execute_pending_email_job(job: PendingAuthEmailJob) -> None:
        """Send verification/reset email in the background and discard unsent tokens on failure."""
        try:
            if job.purpose == EMAIL_VERIFY_PURPOSE:
                delivery = EmailService.send_verification_code(
                    to_email=job.to_email,
                    full_name=job.full_name,
                    code=job.code,
                    expires_minutes=job.expires_minutes,
                )
            else:
                delivery = EmailService.send_password_reset_code(
                    to_email=job.to_email,
                    full_name=job.full_name,
                    code=job.code,
                    expires_minutes=job.expires_minutes,
                )
        except Exception as exc:
            logger.warning("Background auth email delivery raised error=%s", type(exc).__name__)
            delivery = None

        if delivery is not None and delivery.sent:
            return

        if job.use_memory_store:
            UserService._discard_unsent_token(job.token_id, db=None)
            return

        bg_db = SessionLocal()
        if bg_db is None:
            return
        try:
            bg_db.execute(
                delete(AuthActionTokenRecord).where(AuthActionTokenRecord.id == job.token_id)
            )
            bg_db.commit()
        except Exception as exc:
            logger.warning("Background cleanup of undelivered token failed error=%s", type(exc).__name__)
            bg_db.rollback()
        finally:
            bg_db.close()

    @staticmethod
    def reset_password(
        request: ResetPasswordRequest,
        db: Optional[Session] = None,
    ) -> GenericAuthMessageResponse:
        now = _utcnow()
        normalized_email = _normalize_email(request.email)
        code = _validate_six_digit_code(request.code)
        new_pw_hash = hash_password(request.new_password)

        if db is None:
            uid = _memory_store.user_ids_by_email.get(normalized_email)
            user_dict = _memory_store.users_by_id.get(uid) if uid else None
            if not user_dict:
                raise ValueError("Invalid or expired reset code.")
            UserService._consume_action_token(
                user_id=user_dict["id"],
                purpose=PASSWORD_RESET_PURPOSE,
                code=code,
                now=now,
                db=None,
            )
            user_dict["password_hash"] = new_pw_hash
            user_dict["token_version"] = int(user_dict.get("token_version", 1)) + 1
            user_dict["updated_at"] = now
            return GenericAuthMessageResponse(
                message="Password has been reset successfully. Please sign in with your new password.",
            )

        user = db.scalar(select(User).where(User.email == normalized_email))
        if user is None or not user.is_active:
            raise ValueError("Invalid or expired reset code.")

        UserService._consume_action_token(
            user_id=user.id,
            purpose=PASSWORD_RESET_PURPOSE,
            code=code,
            now=now,
            db=db,
        )
        user.password_hash = new_pw_hash
        user.token_version = int(user.token_version or 1) + 1
        user.updated_at = now
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise
        return GenericAuthMessageResponse(
            message="Password has been reset successfully. Please sign in with your new password.",
        )

    @staticmethod
    def resolve_user_id_from_token(token: str, db: Optional[Session] = None) -> str:
        claims = decode_access_token(token, settings.AUTH_SECRET_KEY)
        if not claims:
            raise PermissionError("Invalid or expired authentication token.")
        user_id = str(claims["sub"])
        token_version = claims.get("tv")
        if token_version is None:
            raise PermissionError("Invalid or expired authentication token.")

        if db is None:
            user_dict = _memory_store.users_by_id.get(user_id)
            if not user_dict:
                raise PermissionError("User account not found.")
            if not user_dict.get("email_verified", False):
                raise PermissionError("Please verify your email address before accessing this resource.")
            if int(token_version) != int(user_dict.get("token_version", 1)):
                raise PermissionError("Session has been invalidated. Please sign in again.")
            return user_id

        user = db.get(User, user_id)
        if user is None or not user.is_active:
            raise PermissionError("User account not found or inactive.")
        if not user.email_verified:
            raise PermissionError("Please verify your email address before accessing this resource.")
        if int(token_version) != int(user.token_version or 1):
            raise PermissionError("Session has been invalidated. Please sign in again.")
        return user.id

    @staticmethod
    def get_snapshot(user_id: str, db: Optional[Session] = None) -> UserDataSnapshotResponse:
        if db is None:
            u = _memory_store.users_by_id.get(user_id)
            if not u:
                raise KeyError("User not found.")
            prof = _memory_store.profiles.get(user_id, {})
            prefs = _memory_store.preferences.get(user_id, {})
            contacts = _memory_store.contacts.get(user_id, [])
            history = _memory_store.route_history.get(user_id, [])
            return UserDataSnapshotResponse(
                user=UserSummary(
                    id=u["id"],
                    email=u["email"],
                    full_name=u["full_name"],
                    phone=u["phone"],
                    preferred_language=prof.get("preferred_language", "en"),
                    email_verified=bool(u.get("email_verified", False)),
                    created_at=u["created_at"],
                ),
                emergency_note=prof.get("emergency_note"),
                blood_group=prof.get("blood_group"),
                contacts=[EmergencyContactResponseItem(**c) for c in contacts],
                preferences=PreferencesModel(**prefs),
                route_history=[RouteHistoryItem(**h) for h in history[:25]],
            )

        user = db.get(User, user_id)
        if user is None:
            raise KeyError("User not found.")
        profile = db.scalar(select(UserProfile).where(UserProfile.user_id == user_id))
        prefs = db.scalar(select(UserPreferenceRecord).where(UserPreferenceRecord.user_id == user_id))
        contacts = db.scalars(
            select(EmergencyContactRecord)
            .where(EmergencyContactRecord.user_id == user_id)
            .order_by(EmergencyContactRecord.is_primary.desc(), EmergencyContactRecord.created_at.asc())
        ).all()
        history = db.scalars(
            select(RouteSafetyHistoryRecord)
            .where(RouteSafetyHistoryRecord.user_id == user_id)
            .order_by(RouteSafetyHistoryRecord.created_at.desc())
            .limit(25)
        ).all()

        return UserDataSnapshotResponse(
            user=UserSummary(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                phone=user.phone,
                preferred_language=profile.preferred_language if profile else "en",
                email_verified=bool(user.email_verified),
                created_at=_ensure_utc(user.created_at),
            ),
            emergency_note=profile.emergency_note if profile else None,
            blood_group=profile.blood_group if profile else None,
            contacts=[
                EmergencyContactResponseItem(
                    id=c.id,
                    name=c.name,
                    phone=c.phone,
                    relation=c.relation,
                    is_primary=c.is_primary,
                    created_at=_ensure_utc(c.created_at),
                )
                for c in contacts
            ],
            preferences=PreferencesModel(
                avoid_dark_streets=prefs.avoid_dark_streets if prefs else True,
                require_consent_before_share=prefs.require_consent_before_share if prefs else True,
                shake_shortcut_enabled=prefs.shake_shortcut_enabled if prefs else False,
                store_route_history_consent=prefs.store_route_history_consent if prefs else False,
            ),
            route_history=[
                RouteHistoryItem(
                    id=h.id,
                    origin_label=h.origin_label,
                    destination_label=h.destination_label,
                    safety_score=h.safety_score,
                    risk_level=h.risk_level,
                    distance_meters=h.distance_meters,
                    duration_seconds=h.duration_seconds,
                    is_night_mode=h.is_night_mode,
                    created_at=_ensure_utc(h.created_at),
                )
                for h in history
            ],
        )

    @staticmethod
    def update_profile(
        user_id: str,
        request: ProfileUpdateRequest,
        db: Optional[Session] = None,
    ) -> UserDataSnapshotResponse:
        now = _utcnow()
        if db is None:
            u = _memory_store.users_by_id.get(user_id)
            if not u:
                raise KeyError("User not found.")
            if request.full_name is not None:
                u["full_name"] = request.full_name.strip()
            if request.phone is not None:
                u["phone"] = request.phone.strip() or None
            u["updated_at"] = now
            prof = _memory_store.profiles.setdefault(user_id, {})
            if request.preferred_language is not None:
                prof["preferred_language"] = request.preferred_language
            if request.emergency_note is not None:
                prof["emergency_note"] = request.emergency_note.strip() or None
            if request.blood_group is not None:
                prof["blood_group"] = request.blood_group.strip() or None
            return UserService.get_snapshot(user_id, db=None)

        user = db.get(User, user_id)
        if user is None:
            raise KeyError("User not found.")
        if request.full_name is not None:
            user.full_name = request.full_name.strip()
        if request.phone is not None:
            user.phone = request.phone.strip() or None
        user.updated_at = now

        profile = db.scalar(select(UserProfile).where(UserProfile.user_id == user_id))
        if profile is None:
            profile = UserProfile(user_id=user_id, updated_at=now)
            db.add(profile)
        if request.preferred_language is not None:
            profile.preferred_language = request.preferred_language
        if request.emergency_note is not None:
            profile.emergency_note = request.emergency_note.strip() or None
        if request.blood_group is not None:
            profile.blood_group = request.blood_group.strip() or None
        profile.updated_at = now

        try:
            db.commit()
        except Exception:
            db.rollback()
            raise
        return UserService.get_snapshot(user_id, db=db)

    @staticmethod
    def sync_contacts(
        user_id: str,
        request: EmergencyContactsSyncRequest,
        db: Optional[Session] = None,
    ) -> List[EmergencyContactResponseItem]:
        now = _utcnow()
        if db is None:
            if user_id not in _memory_store.users_by_id:
                raise KeyError("User not found.")
            items = []
            for idx, c in enumerate(request.contacts):
                items.append({
                    "id": c.id or f"cnt_{uuid.uuid4().hex[:10]}",
                    "name": c.name.strip(),
                    "phone": c.phone.strip(),
                    "relation": c.relation.strip() or "Trusted Contact",
                    "is_primary": c.is_primary or idx == 0,
                    "created_at": now,
                })
            _memory_store.contacts[user_id] = items
            return [EmergencyContactResponseItem(**i) for i in items]

        if db.get(User, user_id) is None:
            raise KeyError("User not found.")
        db.execute(delete(EmergencyContactRecord).where(EmergencyContactRecord.user_id == user_id))
        records: List[EmergencyContactRecord] = []
        for idx, c in enumerate(request.contacts):
            rec = EmergencyContactRecord(
                id=c.id or f"cnt_{uuid.uuid4().hex[:10]}",
                user_id=user_id,
                name=c.name.strip(),
                phone=c.phone.strip(),
                relation=c.relation.strip() or "Trusted Contact",
                is_primary=c.is_primary or idx == 0,
                created_at=now,
            )
            db.add(rec)
            records.append(rec)
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise
        return [
            EmergencyContactResponseItem(
                id=r.id,
                name=r.name,
                phone=r.phone,
                relation=r.relation,
                is_primary=r.is_primary,
                created_at=_ensure_utc(r.created_at),
            )
            for r in records
        ]

    @staticmethod
    def update_preferences(
        user_id: str,
        request: PreferencesUpdateRequest,
        db: Optional[Session] = None,
    ) -> PreferencesModel:
        now = _utcnow()
        if db is None:
            if user_id not in _memory_store.users_by_id:
                raise KeyError("User not found.")
            prefs = _memory_store.preferences.setdefault(user_id, {
                "avoid_dark_streets": True,
                "require_consent_before_share": True,
                "shake_shortcut_enabled": False,
                "store_route_history_consent": False,
            })
            for field in (
                "avoid_dark_streets",
                "require_consent_before_share",
                "shake_shortcut_enabled",
                "store_route_history_consent",
            ):
                val = getattr(request, field)
                if val is not None:
                    prefs[field] = val
            return PreferencesModel(**prefs)

        if db.get(User, user_id) is None:
            raise KeyError("User not found.")
        prefs = db.scalar(select(UserPreferenceRecord).where(UserPreferenceRecord.user_id == user_id))
        if prefs is None:
            prefs = UserPreferenceRecord(user_id=user_id, updated_at=now)
            db.add(prefs)
        for field in (
            "avoid_dark_streets",
            "require_consent_before_share",
            "shake_shortcut_enabled",
            "store_route_history_consent",
        ):
            val = getattr(request, field)
            if val is not None:
                setattr(prefs, field, val)
        prefs.updated_at = now
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise
        return PreferencesModel(
            avoid_dark_streets=prefs.avoid_dark_streets,
            require_consent_before_share=prefs.require_consent_before_share,
            shake_shortcut_enabled=prefs.shake_shortcut_enabled,
            store_route_history_consent=prefs.store_route_history_consent,
        )

    @staticmethod
    def record_route_history(
        user_id: str,
        request: RouteHistoryCreateRequest,
        db: Optional[Session] = None,
    ) -> Optional[RouteHistoryItem]:
        """Stores a route safety evaluation ONLY if store_route_history_consent is True."""
        now = _utcnow()
        rec_id = f"rhist_{uuid.uuid4().hex[:12]}"
        if db is None:
            prefs = _memory_store.preferences.get(user_id, {})
            if not prefs.get("store_route_history_consent", False):
                return None
            item = {
                "id": rec_id,
                "origin_label": request.origin_label,
                "destination_label": request.destination_label,
                "safety_score": request.safety_score,
                "risk_level": request.risk_level,
                "distance_meters": request.distance_meters,
                "duration_seconds": request.duration_seconds,
                "is_night_mode": request.is_night_mode,
                "created_at": now,
            }
            _memory_store.route_history.setdefault(user_id, []).insert(0, item)
            return RouteHistoryItem(**item)

        prefs = db.scalar(select(UserPreferenceRecord).where(UserPreferenceRecord.user_id == user_id))
        if prefs is None or not prefs.store_route_history_consent:
            return None
        rec = RouteSafetyHistoryRecord(
            id=rec_id,
            user_id=user_id,
            origin_label=request.origin_label,
            destination_label=request.destination_label,
            safety_score=request.safety_score,
            risk_level=request.risk_level,
            distance_meters=request.distance_meters,
            duration_seconds=request.duration_seconds,
            is_night_mode=request.is_night_mode,
            created_at=now,
        )
        db.add(rec)
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise
        return RouteHistoryItem(
            id=rec.id,
            origin_label=rec.origin_label,
            destination_label=rec.destination_label,
            safety_score=rec.safety_score,
            risk_level=rec.risk_level,
            distance_meters=rec.distance_meters,
            duration_seconds=rec.duration_seconds,
            is_night_mode=rec.is_night_mode,
            created_at=_ensure_utc(rec.created_at),
        )

    @staticmethod
    def clear_route_history(user_id: str, db: Optional[Session] = None) -> int:
        if db is None:
            items = _memory_store.route_history.get(user_id, [])
            count = len(items)
            _memory_store.route_history[user_id] = []
            return count
        res = db.execute(
            delete(RouteSafetyHistoryRecord).where(RouteSafetyHistoryRecord.user_id == user_id)
        )
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise
        return int(res.rowcount or 0)

    @staticmethod
    def _is_within_resend_cooldown(
        *,
        user_id: str,
        purpose: str,
        now: datetime,
        db: Optional[Session],
    ) -> bool:
        if db is None:
            latest = next(
                (
                    tok
                    for tok in reversed(_memory_store.action_tokens)
                    if tok["user_id"] == user_id and tok["purpose"] == purpose
                ),
                None,
            )
            return bool(
                latest and (now - _ensure_utc(latest["created_at"])).total_seconds() < RESEND_COOLDOWN_SECONDS
            )

        latest = db.scalar(
            select(AuthActionTokenRecord)
            .where(
                AuthActionTokenRecord.user_id == user_id,
                AuthActionTokenRecord.purpose == purpose,
            )
            .order_by(AuthActionTokenRecord.created_at.desc())
            .limit(1)
            .with_for_update()
        )
        return bool(
            latest and (now - _ensure_utc(latest.created_at)).total_seconds() < RESEND_COOLDOWN_SECONDS
        )

    @staticmethod
    def _discard_unsent_token(token_id: str, *, db: Optional[Session]) -> None:
        if db is None:
            _memory_store.action_tokens[:] = [
                tok for tok in _memory_store.action_tokens if tok["id"] != token_id
            ]
            return
        db.execute(delete(AuthActionTokenRecord).where(AuthActionTokenRecord.id == token_id))
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise

    @staticmethod
    def _issue_action_token(
        *,
        user_id: str,
        purpose: str,
        ttl_minutes: int,
        now: datetime,
        db: Optional[Session],
    ) -> tuple[str, str]:
        code = generate_six_digit_code()
        token_hash = hash_action_token(
            code,
            purpose=purpose,
            user_id=user_id,
            secret_key=settings.AUTH_SECRET_KEY,
        )
        expires_at = now + timedelta(minutes=ttl_minutes)
        token_id = f"tok_{uuid.uuid4().hex[:16]}"

        if db is None:
            for tok in _memory_store.action_tokens:
                if tok["user_id"] == user_id and tok["purpose"] == purpose and tok["used_at"] is None:
                    tok["used_at"] = now
            _memory_store.action_tokens.append(
                {
                    "id": token_id,
                    "user_id": user_id,
                    "purpose": purpose,
                    "token_hash": token_hash,
                    "attempts": 0,
                    "expires_at": expires_at,
                    "used_at": None,
                    "created_at": now,
                }
            )
            return token_id, code

        # Lock user row where supported (PostgreSQL) to serialize concurrent token issuance.
        db.scalar(select(User).where(User.id == user_id).with_for_update())
        db.execute(
            update(AuthActionTokenRecord)
            .where(
                AuthActionTokenRecord.user_id == user_id,
                AuthActionTokenRecord.purpose == purpose,
                AuthActionTokenRecord.used_at.is_(None),
            )
            .values(used_at=now)
        )
        db.add(
            AuthActionTokenRecord(
                id=token_id,
                user_id=user_id,
                purpose=purpose,
                token_hash=token_hash,
                attempts=0,
                expires_at=expires_at,
                used_at=None,
                created_at=now,
            )
        )
        return token_id, code

    @staticmethod
    def _consume_action_token(
        *,
        user_id: str,
        purpose: str,
        code: str,
        now: datetime,
        db: Optional[Session],
    ) -> None:
        if db is None:
            tok = next(
                (
                    item
                    for item in reversed(_memory_store.action_tokens)
                    if item["user_id"] == user_id
                    and item["purpose"] == purpose
                    and item["used_at"] is None
                ),
                None,
            )
            if tok is None:
                raise ValueError("Invalid or expired code.")
            if _ensure_utc(tok["expires_at"]) < now:
                raise ValueError("Code has expired. Please request a new code.")
            if tok["attempts"] >= MAX_TOKEN_ATTEMPTS:
                raise ValueError("Too many incorrect attempts. Please request a new code.")
            if not verify_action_token_hash(
                code,
                tok["token_hash"],
                purpose=purpose,
                user_id=user_id,
                secret_key=settings.AUTH_SECRET_KEY,
            ):
                tok["attempts"] += 1
                if tok["attempts"] >= MAX_TOKEN_ATTEMPTS:
                    raise ValueError("Too many incorrect attempts. Please request a new code.")
                raise ValueError("Invalid or expired code.")
            tok["used_at"] = now
            return

        tok = db.scalar(
            select(AuthActionTokenRecord)
            .where(
                AuthActionTokenRecord.user_id == user_id,
                AuthActionTokenRecord.purpose == purpose,
                AuthActionTokenRecord.used_at.is_(None),
            )
            .order_by(AuthActionTokenRecord.created_at.desc())
            .limit(1)
            .with_for_update()
        )
        if tok is None:
            raise ValueError("Invalid or expired code.")
        if _ensure_utc(tok.expires_at) < now:
            raise ValueError("Code has expired. Please request a new code.")
        if tok.attempts >= MAX_TOKEN_ATTEMPTS:
            raise ValueError("Too many incorrect attempts. Please request a new code.")
        if not verify_action_token_hash(
            code,
            tok.token_hash,
            purpose=purpose,
            user_id=user_id,
            secret_key=settings.AUTH_SECRET_KEY,
        ):
            res = db.execute(
                update(AuthActionTokenRecord)
                .where(
                    AuthActionTokenRecord.id == tok.id,
                    AuthActionTokenRecord.used_at.is_(None),
                    AuthActionTokenRecord.attempts < MAX_TOKEN_ATTEMPTS,
                )
                .values(attempts=AuthActionTokenRecord.attempts + 1)
            )
            try:
                db.commit()
            except Exception:
                db.rollback()
                raise
            db.refresh(tok)
            if res.rowcount == 0 or tok.attempts >= MAX_TOKEN_ATTEMPTS:
                raise ValueError("Too many incorrect attempts. Please request a new code.")
            raise ValueError("Invalid or expired code.")

        res = db.execute(
            update(AuthActionTokenRecord)
            .where(
                AuthActionTokenRecord.id == tok.id,
                AuthActionTokenRecord.used_at.is_(None),
                AuthActionTokenRecord.attempts < MAX_TOKEN_ATTEMPTS,
            )
            .values(used_at=now)
        )
        if res.rowcount != 1:
            raise ValueError("Invalid or expired code.")

    @staticmethod
    def _build_auth_response(user_summary: UserSummary, *, token_version: int = 1) -> AuthResponse:
        token = create_access_token(
            subject=user_summary.id,
            secret_key=settings.AUTH_SECRET_KEY,
            expires_minutes=settings.AUTH_TOKEN_EXPIRE_MINUTES,
            extra_claims={"email": user_summary.email, "tv": token_version},
        )
        return AuthResponse(
            access_token=token,
            token_type="bearer",
            expires_in_seconds=settings.AUTH_TOKEN_EXPIRE_MINUTES * 60,
            verification_required=False,
            email_sent=False,
            user=user_summary,
        )
