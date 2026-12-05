"""
User Authentication, Profile, Emergency Contacts, Preferences, and
Consent-Gated Route History Service with SQLAlchemy persistence and
in-memory fallback when DATABASE_URL is not configured.
"""
from datetime import datetime, timezone
from typing import Dict, List, Optional
import uuid

from sqlalchemy import select, delete
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import (
    create_access_token,
    decode_access_token,
    hash_password,
    verify_password,
)
from app.models.user_data import (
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
    LoginRequest,
    PreferencesModel,
    PreferencesUpdateRequest,
    ProfileUpdateRequest,
    RegisterRequest,
    RouteHistoryCreateRequest,
    RouteHistoryItem,
    UserDataSnapshotResponse,
    UserSummary,
)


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

    def clear(self) -> None:
        self.users_by_id.clear()
        self.user_ids_by_email.clear()
        self.profiles.clear()
        self.preferences.clear()
        self.contacts.clear()
        self.route_history.clear()


_memory_store = _InMemoryUserStore()


class UserService:
    """Manages user accounts, JWT issuance, profiles, contacts, and route history."""

    @staticmethod
    def clear_in_memory() -> None:
        _memory_store.clear()

    @staticmethod
    def register(request: RegisterRequest, db: Optional[Session] = None) -> AuthResponse:
        now = _utcnow()
        user_id = f"usr_{uuid.uuid4().hex[:12]}"
        pw_hash = hash_password(request.password)

        if db is None:
            if request.email in _memory_store.user_ids_by_email:
                raise ValueError("An account with this email already exists.")
            user_dict = {
                "id": user_id,
                "email": request.email,
                "password_hash": pw_hash,
                "full_name": request.full_name.strip(),
                "phone": request.phone.strip() if request.phone else None,
                "created_at": now,
                "updated_at": now,
            }
            _memory_store.users_by_id[user_id] = user_dict
            _memory_store.user_ids_by_email[request.email] = user_id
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
            return UserService._build_auth_response(
                UserSummary(
                    id=user_id,
                    email=request.email,
                    full_name=user_dict["full_name"],
                    phone=user_dict["phone"],
                    preferred_language=request.preferred_language,
                    created_at=now,
                )
            )

        existing = db.scalar(select(User).where(User.email == request.email))
        if existing is not None:
            raise ValueError("An account with this email already exists.")

        user = User(
            id=user_id,
            email=request.email,
            password_hash=pw_hash,
            full_name=request.full_name.strip(),
            phone=request.phone.strip() if request.phone else None,
            is_active=True,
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
        try:
            db.commit()
        except Exception:
            db.rollback()
            raise

        return UserService._build_auth_response(
            UserSummary(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                phone=user.phone,
                preferred_language=profile.preferred_language,
                created_at=_ensure_utc(user.created_at),
            )
        )

    @staticmethod
    def login(request: LoginRequest, db: Optional[Session] = None) -> AuthResponse:
        if db is None:
            uid = _memory_store.user_ids_by_email.get(request.email)
            user_dict = _memory_store.users_by_id.get(uid) if uid else None
            if not user_dict or not verify_password(request.password, user_dict["password_hash"]):
                raise PermissionError("Invalid email or password.")
            profile = _memory_store.profiles.get(uid, {})
            return UserService._build_auth_response(
                UserSummary(
                    id=user_dict["id"],
                    email=user_dict["email"],
                    full_name=user_dict["full_name"],
                    phone=user_dict["phone"],
                    preferred_language=profile.get("preferred_language", "en"),
                    created_at=user_dict["created_at"],
                )
            )

        user = db.scalar(select(User).where(User.email == request.email))
        if user is None or not user.is_active or not verify_password(request.password, user.password_hash):
            raise PermissionError("Invalid email or password.")

        profile = db.scalar(select(UserProfile).where(UserProfile.user_id == user.id))
        return UserService._build_auth_response(
            UserSummary(
                id=user.id,
                email=user.email,
                full_name=user.full_name,
                phone=user.phone,
                preferred_language=profile.preferred_language if profile else "en",
                created_at=_ensure_utc(user.created_at),
            )
        )

    @staticmethod
    def resolve_user_id_from_token(token: str, db: Optional[Session] = None) -> str:
        claims = decode_access_token(token, settings.AUTH_SECRET_KEY)
        if not claims:
            raise PermissionError("Invalid or expired authentication token.")
        user_id = str(claims["sub"])

        if db is None:
            if user_id not in _memory_store.users_by_id:
                raise PermissionError("User account not found.")
            return user_id

        user = db.get(User, user_id)
        if user is None or not user.is_active:
            raise PermissionError("User account not found or inactive.")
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
    def _build_auth_response(user_summary: UserSummary) -> AuthResponse:
        token = create_access_token(
            subject=user_summary.id,
            secret_key=settings.AUTH_SECRET_KEY,
            expires_minutes=settings.AUTH_TOKEN_EXPIRE_MINUTES,
            extra_claims={"email": user_summary.email},
        )
        return AuthResponse(
            access_token=token,
            token_type="bearer",
            expires_in_seconds=settings.AUTH_TOKEN_EXPIRE_MINUTES * 60,
            user=user_summary,
        )
