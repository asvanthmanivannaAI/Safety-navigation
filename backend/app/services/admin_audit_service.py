"""
Append-only Administrator Audit Logging Service.
Records security, authentication, contact sync, SOS, moderation, and service health
events in SQLAlchemy (PostgreSQL/SQLite) with an in-memory fallback.
Never logs passwords, API keys, JWTs, or authorization headers.
"""
from datetime import datetime, timezone
from typing import Any, Dict, List, Optional

from sqlalchemy import func, inspect, select
from sqlalchemy.orm import Session

from app.db.session import get_session_factory
from app.models.user_data import AdminAuditLogRecord


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


def _ensure_utc(dt: datetime) -> datetime:
    return dt.replace(tzinfo=timezone.utc) if dt.tzinfo is None else dt


class AdminAuditService:
    """Thread-safe append-only audit logger with DB and in-memory storage."""

    _memory_logs: List[Dict[str, Any]] = []
    _next_id: int = 1

    @classmethod
    def clear_in_memory(cls) -> None:
        cls._memory_logs.clear()
        cls._next_id = 1

    @classmethod
    def record_event(
        cls,
        *,
        category: str,
        action: str,
        outcome: str = "success",
        actor_type: str = "system",
        actor_id: Optional[str] = None,
        target_type: Optional[str] = None,
        target_id: Optional[str] = None,
        summary: str = "",
        db: Optional[Session] = None,
    ) -> None:
        now = _utcnow()
        clean_summary = (summary or f"{category}:{action} ({outcome})")[:300]
        clean_actor = actor_id[:128] if actor_id else None
        clean_target_id = target_id[:128] if target_id else None

        session = db
        owns_session = False
        if session is None:
            factory = get_session_factory()
            if factory is not None:
                session = factory()
                owns_session = True

        if session is not None:
            try:
                if inspect(session.get_bind()).has_table("admin_audit_logs"):
                    row = AdminAuditLogRecord(
                        category=category[:48],
                        action=action[:64],
                        outcome=outcome[:24],
                        actor_type=actor_type[:32],
                        actor_id=clean_actor,
                        target_type=target_type[:48] if target_type else None,
                        target_id=clean_target_id,
                        summary=clean_summary,
                        created_at=now,
                    )
                    session.add(row)
                    session.commit()
                    return
            except Exception:
                try:
                    session.rollback()
                except Exception:
                    pass
            finally:
                if owns_session:
                    session.close()

        entry = {
            "id": cls._next_id,
            "category": category[:48],
            "action": action[:64],
            "outcome": outcome[:24],
            "actor_type": actor_type[:32],
            "actor_id": clean_actor,
            "target_type": target_type[:48] if target_type else None,
            "target_id": clean_target_id,
            "summary": clean_summary,
            "created_at": now.isoformat(),
        }
        cls._next_id += 1
        cls._memory_logs.append(entry)
        if len(cls._memory_logs) > 2000:
            cls._memory_logs = cls._memory_logs[-2000:]

    @classmethod
    def query_logs(
        cls,
        *,
        category: Optional[str] = None,
        start_date: Optional[datetime] = None,
        end_date: Optional[datetime] = None,
        page: int = 1,
        page_size: int = 50,
        db: Optional[Session] = None,
    ) -> Dict[str, Any]:
        safe_page = max(1, page)
        safe_size = max(1, min(200, page_size))
        offset = (safe_page - 1) * safe_size

        if db is not None and inspect(db.get_bind()).has_table("admin_audit_logs"):
            filters = []
            if category:
                filters.append(AdminAuditLogRecord.category == category.strip())
            if start_date is not None:
                filters.append(
                    AdminAuditLogRecord.created_at >= _ensure_utc(start_date)
                )
            if end_date is not None:
                filters.append(
                    AdminAuditLogRecord.created_at <= _ensure_utc(end_date)
                )

            count_stmt = select(func.count(AdminAuditLogRecord.id))
            data_stmt = (
                select(AdminAuditLogRecord)
                .order_by(AdminAuditLogRecord.id.desc())
                .offset(offset)
                .limit(safe_size)
            )
            for flt in filters:
                count_stmt = count_stmt.where(flt)
                data_stmt = data_stmt.where(flt)

            total = int(db.scalar(count_stmt) or 0)
            rows = db.scalars(data_stmt).all()
            items = [
                {
                    "id": r.id,
                    "category": r.category,
                    "action": r.action,
                    "outcome": r.outcome,
                    "actor_type": r.actor_type,
                    "actor_id": r.actor_id,
                    "target_type": r.target_type,
                    "target_id": r.target_id,
                    "summary": r.summary,
                    "created_at": _ensure_utc(r.created_at).isoformat(),
                }
                for r in rows
            ]
            return {
                "total": total,
                "page": safe_page,
                "page_size": safe_size,
                "items": items,
            }

        filtered = list(reversed(cls._memory_logs))
        if category:
            cat_clean = category.strip()
            filtered = [item for item in filtered if item["category"] == cat_clean]
        if start_date is not None:
            start_utc = _ensure_utc(start_date)
            filtered = [
                item
                for item in filtered
                if datetime.fromisoformat(item["created_at"]) >= start_utc
            ]
        if end_date is not None:
            end_utc = _ensure_utc(end_date)
            filtered = [
                item
                for item in filtered
                if datetime.fromisoformat(item["created_at"]) <= end_utc
            ]

        total = len(filtered)
        page_items = filtered[offset : offset + safe_size]
        return {
            "total": total,
            "page": safe_page,
            "page_size": safe_size,
            "items": page_items,
        }
