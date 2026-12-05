"""Initial SafeRoute PostgreSQL/PostGIS & SQLite schema.

Revision ID: 20261205_0001
Revises:
Create Date: 2026-12-05
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from geoalchemy2 import Geography


revision: str = "20261205_0001"
down_revision: Union[str, Sequence[str], None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def _is_postgresql() -> bool:
    return op.get_bind().dialect.name == "postgresql"


def _geo_point_type():
    return Geography(geometry_type="POINT", srid=4326, spatial_index=False).with_variant(
        sa.Text(), "sqlite"
    )


def upgrade() -> None:
    if _is_postgresql():
        op.execute("CREATE EXTENSION IF NOT EXISTS postgis")

    op.create_table(
        "community_reports",
        sa.Column("id", sa.String(length=32), nullable=False),
        sa.Column("category", sa.String(length=40), nullable=False),
        sa.Column("description", sa.Text(), nullable=True),
        sa.Column("latitude", sa.Float(), nullable=False),
        sa.Column("longitude", sa.Float(), nullable=False),
        sa.Column("location", _geo_point_type(), nullable=False),
        sa.Column("reported_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("status", sa.String(length=20), server_default="Pending", nullable=False),
        sa.Column("moderation_note", sa.String(length=250), nullable=True),
        sa.Column("moderated_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("is_demo_data", sa.Boolean(), server_default="false", nullable=False),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_community_reports_category_expires", "community_reports", ["category", "expires_at"])
    op.create_index("ix_community_reports_reported_at", "community_reports", ["reported_at"])
    if _is_postgresql():
        op.create_index("ix_community_reports_location_gist", "community_reports", ["location"], postgresql_using="gist")

    op.create_table(
        "sos_alerts",
        sa.Column("alert_id", sa.String(length=32), nullable=False),
        sa.Column("user_id", sa.String(length=64), nullable=True),
        sa.Column("user_name", sa.String(length=120), nullable=False),
        sa.Column("status", sa.String(length=20), nullable=False),
        sa.Column("status_label", sa.String(length=120), nullable=False),
        sa.Column("is_demo_mode", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("emergency_services_notified", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("include_location", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("latitude", sa.Float(), nullable=True),
        sa.Column("longitude", sa.Float(), nullable=True),
        sa.Column("accuracy_meters", sa.Float(), nullable=True),
        sa.Column("location", _geo_point_type(), nullable=True),
        sa.Column("google_maps_link", sa.String(length=255), nullable=True),
        sa.Column("prepared_message", sa.Text(), nullable=False),
        sa.Column("custom_note", sa.String(length=300), nullable=True),
        sa.Column("explicit_consent_confirmed", sa.Boolean(), nullable=False),
        sa.Column("honest_notice", sa.Text(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.PrimaryKeyConstraint("alert_id"),
    )
    op.create_index("ix_sos_alerts_user_id", "sos_alerts", ["user_id"])
    op.create_index("ix_sos_alerts_status_created", "sos_alerts", ["status", "created_at"])
    if _is_postgresql():
        op.create_index("ix_sos_alerts_location_gist", "sos_alerts", ["location"], postgresql_using="gist")

    op.create_table(
        "sos_contact_statuses",
        sa.Column("id", sa.Integer(), autoincrement=True, nullable=False),
        sa.Column("alert_id", sa.String(length=32), nullable=False),
        sa.Column("name", sa.String(length=120), nullable=False),
        sa.Column("phone", sa.String(length=32), nullable=False),
        sa.Column("status", sa.String(length=32), nullable=False),
        sa.Column("detail", sa.String(length=300), nullable=False),
        sa.ForeignKeyConstraint(["alert_id"], ["sos_alerts.alert_id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_sos_contact_statuses_alert_id", "sos_contact_statuses", ["alert_id"])

    op.create_table(
        "users",
        sa.Column("id", sa.String(length=64), nullable=False),
        sa.Column("email", sa.String(length=255), nullable=False),
        sa.Column("password_hash", sa.String(length=255), nullable=False),
        sa.Column("full_name", sa.String(length=120), nullable=False),
        sa.Column("phone", sa.String(length=32), nullable=True),
        sa.Column("is_active", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("email"),
    )
    op.create_index("ix_users_email", "users", ["email"])
    op.create_index("ix_users_created_at", "users", ["created_at"])

    op.create_table(
        "user_profiles",
        sa.Column("id", sa.Integer(), autoincrement=True, nullable=False),
        sa.Column("user_id", sa.String(length=64), nullable=False),
        sa.Column("preferred_language", sa.String(length=10), server_default="en", nullable=False),
        sa.Column("emergency_note", sa.String(length=500), nullable=True),
        sa.Column("blood_group", sa.String(length=16), nullable=True),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("user_id"),
    )

    op.create_table(
        "emergency_contacts",
        sa.Column("id", sa.String(length=64), nullable=False),
        sa.Column("user_id", sa.String(length=64), nullable=False),
        sa.Column("name", sa.String(length=120), nullable=False),
        sa.Column("phone", sa.String(length=32), nullable=False),
        sa.Column("relation", sa.String(length=64), server_default="Trusted Contact", nullable=False),
        sa.Column("is_primary", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_emergency_contacts_user_id", "emergency_contacts", ["user_id"])

    op.create_table(
        "user_preferences",
        sa.Column("id", sa.Integer(), autoincrement=True, nullable=False),
        sa.Column("user_id", sa.String(length=64), nullable=False),
        sa.Column("avoid_dark_streets", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("require_consent_before_share", sa.Boolean(), server_default="true", nullable=False),
        sa.Column("shake_shortcut_enabled", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("store_route_history_consent", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("user_id"),
    )

    op.create_table(
        "route_safety_history",
        sa.Column("id", sa.String(length=64), nullable=False),
        sa.Column("user_id", sa.String(length=64), nullable=False),
        sa.Column("origin_label", sa.String(length=200), nullable=True),
        sa.Column("destination_label", sa.String(length=200), nullable=False),
        sa.Column("safety_score", sa.Integer(), nullable=False),
        sa.Column("risk_level", sa.String(length=32), nullable=False),
        sa.Column("distance_meters", sa.Float(), nullable=False),
        sa.Column("duration_seconds", sa.Float(), nullable=False),
        sa.Column("is_night_mode", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"], ondelete="CASCADE"),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_route_safety_history_user_id", "route_safety_history", ["user_id"])
    op.create_index("ix_route_safety_history_created_at", "route_safety_history", ["created_at"])

    op.create_table(
        "emergency_event_records",
        sa.Column("id", sa.String(length=64), nullable=False),
        sa.Column("alert_id", sa.String(length=64), nullable=False),
        sa.Column("user_id", sa.String(length=64), nullable=True),
        sa.Column("event_type", sa.String(length=32), nullable=False),
        sa.Column("detail", sa.String(length=500), nullable=True),
        sa.Column("location_shared", sa.Boolean(), server_default="false", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index("ix_emergency_event_records_alert_id", "emergency_event_records", ["alert_id"])
    op.create_index("ix_emergency_event_records_user_id", "emergency_event_records", ["user_id"])
    op.create_index("ix_emergency_event_records_created_at", "emergency_event_records", ["created_at"])


def downgrade() -> None:
    op.drop_index("ix_emergency_event_records_created_at", table_name="emergency_event_records")
    op.drop_index("ix_emergency_event_records_user_id", table_name="emergency_event_records")
    op.drop_index("ix_emergency_event_records_alert_id", table_name="emergency_event_records")
    op.drop_table("emergency_event_records")

    op.drop_index("ix_route_safety_history_created_at", table_name="route_safety_history")
    op.drop_index("ix_route_safety_history_user_id", table_name="route_safety_history")
    op.drop_table("route_safety_history")

    op.drop_table("user_preferences")

    op.drop_index("ix_emergency_contacts_user_id", table_name="emergency_contacts")
    op.drop_table("emergency_contacts")

    op.drop_table("user_profiles")

    op.drop_index("ix_users_created_at", table_name="users")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_table("users")

    op.drop_index("ix_sos_contact_statuses_alert_id", table_name="sos_contact_statuses")
    op.drop_table("sos_contact_statuses")

    if _is_postgresql():
        op.drop_index("ix_sos_alerts_location_gist", table_name="sos_alerts")
    op.drop_index("ix_sos_alerts_status_created", table_name="sos_alerts")
    op.drop_index("ix_sos_alerts_user_id", table_name="sos_alerts")
    op.drop_table("sos_alerts")

    if _is_postgresql():
        op.drop_index("ix_community_reports_location_gist", table_name="community_reports")
    op.drop_index("ix_community_reports_reported_at", table_name="community_reports")
    op.drop_index("ix_community_reports_category_expires", table_name="community_reports")
    op.drop_table("community_reports")
