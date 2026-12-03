"""
Pydantic schemas for Stage 8 Emergency SOS Alerts, Consent & Delivery Status.
"""
from typing import List, Literal, Optional
from pydantic import BaseModel, Field

SosStatusLiteral = Literal[
    "pending",
    "sent",
    "failed",
    "demo_only",
    "cancelled",
    "stopped",
]


class EmergencyContactSchema(BaseModel):
    id: str = Field(..., min_length=1, description="Unique contact identifier")
    name: str = Field(..., min_length=1, max_length=120, description="Trusted contact name")
    phone: str = Field(..., min_length=3, max_length=40, description="Contact phone number")
    relation: str = Field("Trusted Contact", max_length=60, description="Relationship to user")


class SosLocationSchema(BaseModel):
    latitude: float = Field(..., ge=-90.0, le=90.0, description="GPS latitude in decimal degrees")
    longitude: float = Field(..., ge=-180.0, le=180.0, description="GPS longitude in decimal degrees")
    accuracy_meters: Optional[float] = Field(None, ge=0.0, description="Horizontal GPS accuracy in meters")


class SosTriggerRequest(BaseModel):
    user_name: str = Field("Ananya Sharma", min_length=1, max_length=120, description="Sender display name")
    location: Optional[SosLocationSchema] = Field(None, description="Current GPS coordinates when available")
    include_location: bool = Field(True, description="Whether user consented to attach GPS location")
    contacts: List[EmergencyContactSchema] = Field(..., min_length=1, description="Selected trusted emergency contacts")
    custom_note: Optional[str] = Field(None, max_length=300, description="Optional note from sender")
    explicit_consent_confirmed: bool = Field(..., description="Must be True confirming explicit user consent")


class SosContactStatus(BaseModel):
    contact_id: str
    contact_name: str
    phone: str
    status: SosStatusLiteral
    channel: str
    detail: str


class SosAlertResponse(BaseModel):
    alert_id: str
    status: SosStatusLiteral
    status_label: str
    is_demo_mode: bool = True
    emergency_services_notified: bool = Field(
        False,
        description="Honest indicator: police/112 emergency services are NOT automatically contacted.",
    )
    google_maps_link: Optional[str] = None
    prepared_message: str
    contact_statuses: List[SosContactStatus]
    honest_notice: str
    created_at: str
    updated_at: str


class SosActionRequest(BaseModel):
    reason: Optional[str] = Field(None, max_length=250)
    channel: Optional[str] = Field(None, max_length=60)


class SosGatewayStatusResponse(BaseModel):
    status: str
    sms_gateway_configured: bool
    emergency_dispatch_integrated: bool
    mode: str
    notice: str
