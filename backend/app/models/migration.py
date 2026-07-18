from __future__ import annotations

from datetime import UTC, datetime
from uuid import uuid4

from sqlalchemy import DateTime, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.db.session import Base


def _uuid() -> str:
    return str(uuid4())


def _utcnow() -> datetime:
    return datetime.now(tz=UTC)


class MigrationLog(Base):
    """Audit record for a legacy-workbook import run (08_MIGRATION.md:
    'Record: Date, User, Source file, Imported/Skipped/Failed records,
    Duration, Status. Store in migration_logs table.')."""

    __tablename__ = 'migration_logs'

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    source_file: Mapped[str] = mapped_column(String(255), nullable=False)
    mode: Mapped[str] = mapped_column(String(10), nullable=False)  # 'dry_run' | 'commit'
    status: Mapped[str] = mapped_column(String(20), nullable=False)  # 'success' | 'failed'
    rows_read: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rows_imported: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rows_skipped: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    rows_failed: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    duration_seconds: Mapped[float] = mapped_column(nullable=False, default=0)
    details: Mapped[str | None] = mapped_column(Text, nullable=True)  # JSON blob: reconciliation + errors
    performed_by: Mapped[str | None] = mapped_column(String(36), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)
