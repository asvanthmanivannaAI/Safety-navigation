"""
Pydantic schemas for User Authentication, Profile, Trusted Contacts,
Preferences, and Consent-Gated Route Safety History.
"""
from datetime import datetime
from typing import List, Optional
from pydantic import BaseModel, Field, field_validator


class RegisterRequest(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)
    password: str = Field(..., min_length=8, max_length=128)
    full_name: str = Field(..., min_length=2, max_length=120)
    phone: Optional[str] = Field(default=None, max_length=32)
    preferred_language: str = Field(default="en", max_length=10)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, v: str) -> str:
        cleaned = v.strip().lower()
        if "@" not in cleaned or "." not in cleaned.split("@")[-1]:
            raise ValueError("Please provide a valid email address.")
        return cleaned


class LoginRequest(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)
    password: str = Field(..., min_length=1, max_length=128)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, v: str) -> str:
        return v.strip().lower()


class UserSummary(BaseModel):
    id: str
    email: str
    full_name: str
    phone: Optional[str] = None
    preferred_language: str = "en"
    email_verified: bool = False
    created_at: datetime


class AuthResponse(BaseModel):
    access_token: Optional[str] = None
    token_type: str = "bearer"
    expires_in_seconds: int = 0
    verification_required: bool = False
    email_sent: bool = False
    message: Optional[str] = None
    user: UserSummary


class VerifyEmailRequest(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)
    code: str = Field(..., min_length=6, max_length=12)


class ResendVerificationRequest(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)


class ForgotPasswordRequest(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)


class ResetPasswordRequest(BaseModel):
    email: str = Field(..., min_length=5, max_length=255)
    code: str = Field(..., min_length=6, max_length=12)
    new_password: str = Field(..., min_length=8, max_length=128)


class GenericAuthMessageResponse(BaseModel):
    message: str


class ProfileUpdateRequest(BaseModel):
    full_name: Optional[str] = Field(default=None, min_length=2, max_length=120)
    phone: Optional[str] = Field(default=None, max_length=32)
    preferred_language: Optional[str] = Field(default=None, max_length=10)
    emergency_note: Optional[str] = Field(default=None, max_length=500)
    blood_group: Optional[str] = Field(default=None, max_length=16)


class EmergencyContactSyncItem(BaseModel):
    id: Optional[str] = Field(default=None, max_length=64)
    name: str = Field(..., min_length=1, max_length=120)
    phone: str = Field(..., min_length=5, max_length=32)
    relation: str = Field(default="Trusted Contact", max_length=64)
    is_primary: bool = False


class EmergencyContactsSyncRequest(BaseModel):
    contacts: List[EmergencyContactSyncItem] = Field(default_factory=list, max_length=10)


class EmergencyContactResponseItem(BaseModel):
    id: str
    name: str
    phone: str
    relation: str
    is_primary: bool
    created_at: datetime


class PreferencesModel(BaseModel):
    avoid_dark_streets: bool = True
    require_consent_before_share: bool = True
    shake_shortcut_enabled: bool = False
    store_route_history_consent: bool = False


class PreferencesUpdateRequest(BaseModel):
    avoid_dark_streets: Optional[bool] = None
    require_consent_before_share: Optional[bool] = None
    shake_shortcut_enabled: Optional[bool] = None
    store_route_history_consent: Optional[bool] = None


class RouteHistoryCreateRequest(BaseModel):
    origin_label: Optional[str] = Field(default=None, max_length=200)
    destination_label: str = Field(..., min_length=1, max_length=200)
    safety_score: int = Field(..., ge=0, le=100)
    risk_level: str = Field(..., min_length=1, max_length=32)
    distance_meters: float = Field(..., ge=0.0)
    duration_seconds: float = Field(..., ge=0.0)
    is_night_mode: bool = False


class RouteHistoryItem(BaseModel):
    id: str
    origin_label: Optional[str] = None
    destination_label: str
    safety_score: int
    risk_level: str
    distance_meters: float
    duration_seconds: float
    is_night_mode: bool
    created_at: datetime


class UserDataSnapshotResponse(BaseModel):
    user: UserSummary
    emergency_note: Optional[str] = None
    blood_group: Optional[str] = None
    contacts: List[EmergencyContactResponseItem] = Field(default_factory=list)
    preferences: PreferencesModel
    route_history: List[RouteHistoryItem] = Field(default_factory=list)
