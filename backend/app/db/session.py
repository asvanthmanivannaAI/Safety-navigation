"""
Database engine and session management for SafeRoute.
Lazy initialization ensures the application can import and run safely
when DATABASE_URL is not configured, without connecting at import time.
"""
from typing import Generator, Optional

from sqlalchemy import Engine, create_engine
from sqlalchemy.orm import Session, sessionmaker

from app.core.config import settings

_engine: Optional[Engine] = None
_session_factory: Optional[sessionmaker[Session]] = None


def is_database_configured() -> bool:
    """Returns True when DATABASE_URL is present in settings."""
    return settings.is_database_configured()


def get_engine() -> Optional[Engine]:
    """
    Lazily creates and returns the SQLAlchemy Engine with pool_pre_ping=True,
    or None if DATABASE_URL is not configured.
    """
    global _engine, _session_factory
    db_url = settings.sqlalchemy_database_url
    if not db_url:
        return None
    if _engine is None:
        _engine = create_engine(
            db_url,
            pool_pre_ping=True,
            future=True,
        )
        _session_factory = sessionmaker(
            bind=_engine,
            autocommit=False,
            autoflush=False,
            expire_on_commit=False,
            class_=Session,
        )
    return _engine


def get_session_factory() -> Optional[sessionmaker[Session]]:
    """Returns the configured sessionmaker, or None if DATABASE_URL is unset."""
    if _session_factory is None:
        get_engine()
    return _session_factory


def SessionLocal() -> Optional[Session]:
    """Opens a fresh request-independent SQLAlchemy Session, or None if unconfigured."""
    factory = get_session_factory()
    return factory() if factory is not None else None


def reset_db_engine() -> None:
    """Disposes the cached engine and resets session factory (for tests/reconfig)."""
    global _engine, _session_factory
    if _engine is not None:
        _engine.dispose()
    _engine = None
    _session_factory = None


def get_db() -> Generator[Session, None, None]:
    """FastAPI dependency yielding a SQLAlchemy Session and closing it safely."""
    factory = get_session_factory()
    if factory is None:
        raise RuntimeError("DATABASE_URL is not configured.")
    db = factory()
    try:
        yield db
    finally:
        db.close()


def get_optional_db() -> Generator[Optional[Session], None, None]:
    """FastAPI dependency yielding a SQLAlchemy Session when configured, else None."""
    factory = get_session_factory()
    if factory is None:
        yield None
        return
    db = factory()
    try:
        yield db
    finally:
        db.close()
