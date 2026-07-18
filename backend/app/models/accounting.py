from __future__ import annotations

from datetime import UTC, date, datetime
from decimal import Decimal
from uuid import uuid4

from sqlalchemy import Date, DateTime, ForeignKey, Integer, Numeric, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.session import Base


def _uuid() -> str:
    return str(uuid4())


def _utcnow() -> datetime:
    return datetime.now(tz=UTC)


class AccountLedger(Base):
    __tablename__ = 'account_ledgers'

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    legacy_account_no: Mapped[str | None] = mapped_column(String(50), unique=True, index=True, nullable=True)
    name: Mapped[str] = mapped_column(String(150), unique=True, index=True, nullable=False)
    category: Mapped[str | None] = mapped_column(String(50), index=True, nullable=True)
    address: Mapped[str | None] = mapped_column(Text, nullable=True)
    phone: Mapped[str | None] = mapped_column(String(32), nullable=True)
    opening_balance: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    customer_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('customers.id'), nullable=True)
    supplier_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('suppliers.id'), nullable=True)
    parent_account_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('account_ledgers.id'), index=True, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, onupdate=_utcnow, nullable=False)
    created_by: Mapped[str | None] = mapped_column(String(36), nullable=True)
    updated_by: Mapped[str | None] = mapped_column(String(36), nullable=True)
    is_active: Mapped[bool] = mapped_column(default=True, nullable=False)


class FinancialDocument(Base):
    __tablename__ = 'financial_documents'

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    document_type: Mapped[str] = mapped_column(String(32), index=True, nullable=False)
    document_no: Mapped[str] = mapped_column(String(50), unique=True, index=True, nullable=False)
    document_date: Mapped[datetime] = mapped_column(DateTime(timezone=True), index=True, nullable=False)
    status: Mapped[str] = mapped_column(String(20), default='posted', index=True, nullable=False)
    customer_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('customers.id'), nullable=True)
    supplier_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('suppliers.id'), nullable=True)
    account_ledger_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('account_ledgers.id'), nullable=True)
    party_name: Mapped[str | None] = mapped_column(String(150), nullable=True)
    reference_no: Mapped[str | None] = mapped_column(String(100), nullable=True)
    vehicle_no: Mapped[str | None] = mapped_column(String(50), nullable=True)
    driver_name: Mapped[str | None] = mapped_column(String(100), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    payment_method: Mapped[str | None] = mapped_column(String(10), nullable=True)
    total_quantity: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    total_amount: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, onupdate=_utcnow, nullable=False)
    created_by: Mapped[str | None] = mapped_column(String(36), nullable=True)
    updated_by: Mapped[str | None] = mapped_column(String(36), nullable=True)
    is_active: Mapped[bool] = mapped_column(default=True, nullable=False)

    lines: Mapped[list[FinancialDocumentLine]] = relationship(
        back_populates='document', cascade='all, delete-orphan', lazy='selectin'
    )


class FinancialDocumentLine(Base):
    __tablename__ = 'financial_document_lines'

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    document_id: Mapped[str] = mapped_column(String(36), ForeignKey('financial_documents.id'), index=True, nullable=False)
    line_no: Mapped[int] = mapped_column(nullable=False)
    steel_item_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('steel_items.id'), nullable=True)
    legacy_item_name: Mapped[str | None] = mapped_column(String(150), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    quantity_kg: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    rate: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    amount: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, onupdate=_utcnow, nullable=False)

    document: Mapped[FinancialDocument] = relationship(back_populates='lines', lazy='selectin')


class StockTransaction(Base):
    __tablename__ = 'stock_transactions'

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    document_id: Mapped[str | None] = mapped_column(String(36), index=True, nullable=True)
    document_type: Mapped[str] = mapped_column(String(32), index=True, nullable=False)
    document_no: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    transaction_type: Mapped[str] = mapped_column(String(50), index=True, nullable=False)
    transaction_date: Mapped[datetime] = mapped_column(DateTime(timezone=True), index=True, nullable=False)
    steel_item_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('steel_items.id'), nullable=True)
    legacy_item_name: Mapped[str | None] = mapped_column(String(150), nullable=True)
    party_name: Mapped[str | None] = mapped_column(String(150), nullable=True)
    quantity_kg: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    direction: Mapped[str] = mapped_column(String(12), nullable=False)
    vehicle_no: Mapped[str | None] = mapped_column(String(50), nullable=True)
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    legacy_sr_no: Mapped[int | None] = mapped_column(Integer, index=True, nullable=True)
    legacy_row_no: Mapped[int | None] = mapped_column(Integer, unique=True, index=True, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, onupdate=_utcnow, nullable=False)


class StockLedger(Base):
    """Periodic snapshot of stock balances per item per date, aggregated
    from StockTransaction. Used for historical/aging analysis without
    re-aggregating the full transaction history on every query."""

    __tablename__ = 'stock_ledger'
    __table_args__ = (UniqueConstraint('steel_item_id', 'ledger_date', name='uq_stock_ledger_item_date'),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    steel_item_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('steel_items.id'), index=True, nullable=True)
    ledger_date: Mapped[date] = mapped_column(Date, index=True, nullable=False)
    opening_balance: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    inward_qty: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    outward_qty: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    closing_balance: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)


class LedgerEntry(Base):
    __tablename__ = 'ledger_entries'

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=_uuid)
    document_id: Mapped[str | None] = mapped_column(String(36), index=True, nullable=True)
    account_ledger_id: Mapped[str | None] = mapped_column(String(36), ForeignKey('account_ledgers.id'), nullable=True)
    ledger_name: Mapped[str] = mapped_column(String(150), index=True, nullable=False)
    entry_type: Mapped[str] = mapped_column(String(12), nullable=False)
    amount: Mapped[Decimal] = mapped_column(Numeric(18, 3), default=0, nullable=False)
    narration: Mapped[str | None] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, nullable=False)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow, onupdate=_utcnow, nullable=False)