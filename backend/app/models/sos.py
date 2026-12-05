"""
SQLAlchemy ORM models for Emergency SOS Alerts and per-contact delivery statuses (Stage 8).
"""
from datetime import datetime
from typing import List, Optional

from geoalchemy2 import Geography
from sqlalchemy import Boolean, DateTime, Float, ForeignKey, Index, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base


class SosAlert(Base):
    """Consent-verified SOS alert record with optional PostGIS point location."""

    __tablename__ = "sos_alerts"

    alert_id: Mapped[str] = mapped_column(String(32), primary_key=True)
    user_id: Mapped[Optional[str]] = mapped_column(String(64), nullable=True, index=True)
    user_name: Mapped[str] = mapped_column(String(120), nullable=False)
    status: Mapped[str] = mapped_column(String(20), nullable=False)
    status_label: Mapped[str] = mapped_column(String(120), nullable=False)
    is_demo_mode: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=True,
        server_default="true",
    )
    emergency_services_notified: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default="false",
    )
    include_location: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=True,
        server_default="true",
    )
    latitude: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    longitude: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    accuracy_meters: Mapped[Optional[float]] = mapped_column(Float, nullable=True)
    location: Mapped[Optional[object]] = mapped_column(
        Geography(geometry_type="POINT", srid=4326, spatial_index=False).with_variant(
            Text(), "sqlite"
        ),
        nullable=True,
    )
    google_maps_link: Mapped[Optional[str]] = mapped_column(String(255), nullable=True)
    prepared_message: Mapped[str] = mapped_column(Text, nullable=False)
    custom_note: Mapped[Optional[str]] = mapped_column(String(300), nullable=True)
    explicit_consent_confirmed: Mapped[bool] = mapped_column(Boolean, nullable=False)
    honest_notice: Mapped[str] = mapped_column(Text, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)

    contact_statuses: Mapped[List["SosContactStatusRecord"]] = relationship(
        "SosContactStatusRecord",
        back_populates="alert",
        cascade="all, delete-orphan",
        passive_deletes=True,
    )

    __table_args__ = (
        Index("ix_sos_alerts_location_gist", "location", postgresql_using="gist"),
        Index("ix_sos_alerts_status_created", "status", "created_at"),
    )


class SosContactStatusRecord(Base):
    """Per-recipient delivery/handoff status associated with a parent SosAlert."""

    __tablename__ = "sos_contact_statuses"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, autoincrement=True)
    alert_id: Mapped[str] = mapped_column(
        String(32),
        ForeignKey("sos_alerts.alert_id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    contact_id: Mapped[str] = mapped_column(String(64), nullable=False)
    contact_name: Mapped[str] = mapped_column(String(120), nullable=False)
    phone: Mapped[str] = mapped_column(String(40), nullable=False)
    status: Mapped[str] = mapped_column(String(20), nullable=False)
    channel: Mapped[str] = mapped_column(String(60), nullable=False)
    detail: Mapped[str] = mapped_column(Text, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)

    alert: Mapped["SosAlert"] = relationship(
        "SosAlert",
        back_populates="contact_statuses",
    )
