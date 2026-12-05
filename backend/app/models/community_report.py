"""
SQLAlchemy ORM model for anonymous Community Safety Reports (Stage 9).
"""
from datetime import datetime
from typing import Optional

from geoalchemy2 import Geography
from sqlalchemy import Boolean, DateTime, Float, Index, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base


class CommunityReport(Base):
    """Persisted anonymous community hazard report with PostGIS spatial indexing."""

    __tablename__ = "community_reports"

    id: Mapped[str] = mapped_column(String(32), primary_key=True)
    category: Mapped[str] = mapped_column(String(40), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(Text, nullable=True)
    latitude: Mapped[float] = mapped_column(Float, nullable=False)
    longitude: Mapped[float] = mapped_column(Float, nullable=False)
    location: Mapped[object] = mapped_column(
        Geography(geometry_type="POINT", srid=4326, spatial_index=False).with_variant(
            Text(), "sqlite"
        ),
        nullable=False,
    )
    reported_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
    )
    expires_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        nullable=False,
    )
    status: Mapped[str] = mapped_column(
        String(20),
        nullable=False,
        default="Pending",
        server_default="Pending",
    )
    moderation_note: Mapped[Optional[str]] = mapped_column(
        String(250),
        nullable=True,
    )
    moderated_at: Mapped[Optional[datetime]] = mapped_column(
        DateTime(timezone=True),
        nullable=True,
    )
    is_demo_data: Mapped[bool] = mapped_column(
        Boolean,
        nullable=False,
        default=False,
        server_default="false",
    )

    __table_args__ = (
        Index("ix_community_reports_location_gist", "location", postgresql_using="gist"),
        Index("ix_community_reports_category_expires", "category", "expires_at"),
        Index("ix_community_reports_reported_at", "reported_at"),
    )
