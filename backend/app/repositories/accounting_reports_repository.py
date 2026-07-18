from __future__ import annotations

from datetime import datetime

from sqlalchemy import case, func, select
from sqlalchemy.orm import Session

from app.models.accounting import AccountLedger, LedgerEntry


class AccountingReportsRepository:
    def trial_balance_rows(self, db: Session) -> list[tuple[str | None, str, str | None, float, float]]:
        """One row per distinct (account_ledger_id, ledger_name), covering both
        real AccountLedger postings and pseudo-accounts (Cash, Sales, Purchases)
        that only ever appear as a free-text ledger_name with no FK."""
        query = (
            select(
                LedgerEntry.account_ledger_id,
                LedgerEntry.ledger_name,
                AccountLedger.category,
                func.coalesce(func.sum(case((LedgerEntry.entry_type == 'debit', LedgerEntry.amount), else_=0)), 0),
                func.coalesce(func.sum(case((LedgerEntry.entry_type == 'credit', LedgerEntry.amount), else_=0)), 0),
            )
            .outerjoin(AccountLedger, AccountLedger.id == LedgerEntry.account_ledger_id)
            .group_by(LedgerEntry.account_ledger_id, LedgerEntry.ledger_name, AccountLedger.category)
        )
        return [(row[0], row[1], row[2], float(row[3] or 0), float(row[4] or 0)) for row in db.execute(query).all()]

    def account_totals(self, db: Session, account_ledger_id: str, *, before: datetime | None = None) -> tuple[float, float]:
        query = select(
            func.coalesce(func.sum(case((LedgerEntry.entry_type == 'debit', LedgerEntry.amount), else_=0)), 0),
            func.coalesce(func.sum(case((LedgerEntry.entry_type == 'credit', LedgerEntry.amount), else_=0)), 0),
        ).where(LedgerEntry.account_ledger_id == account_ledger_id)
        if before is not None:
            query = query.where(LedgerEntry.created_at < before)
        debit, credit = db.execute(query).one()
        return float(debit or 0), float(credit or 0)

    def ledger_statement_entries(
        self,
        db: Session,
        account_ledger_id: str,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
    ) -> list[LedgerEntry]:
        query = select(LedgerEntry).where(LedgerEntry.account_ledger_id == account_ledger_id)
        if date_from is not None:
            query = query.where(LedgerEntry.created_at >= date_from)
        if date_to is not None:
            query = query.where(LedgerEntry.created_at <= date_to)
        return list(db.scalars(query.order_by(LedgerEntry.created_at.asc())).all())

    def book_entries(
        self,
        db: Session,
        ledger_name: str,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
    ) -> list[LedgerEntry]:
        query = select(LedgerEntry).where(LedgerEntry.ledger_name == ledger_name)
        if date_from is not None:
            query = query.where(LedgerEntry.created_at >= date_from)
        if date_to is not None:
            query = query.where(LedgerEntry.created_at <= date_to)
        return list(db.scalars(query.order_by(LedgerEntry.created_at.asc())).all())

    def credit_book_entries(
        self,
        db: Session,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
    ) -> list[LedgerEntry]:
        """Entries posted against a real account ledger (customer, supplier,
        voucher account) rather than a Cash/Sales/Purchases pseudo-account."""
        query = select(LedgerEntry).where(LedgerEntry.account_ledger_id.is_not(None))
        if date_from is not None:
            query = query.where(LedgerEntry.created_at >= date_from)
        if date_to is not None:
            query = query.where(LedgerEntry.created_at <= date_to)
        return list(db.scalars(query.order_by(LedgerEntry.created_at.asc())).all())

    def accounts_by_category(self, db: Session, category: str) -> list[AccountLedger]:
        query = select(AccountLedger).where(AccountLedger.category == category, AccountLedger.is_active.is_(True))
        return list(db.scalars(query.order_by(AccountLedger.name.asc())).all())

    def reconciliation_totals(self, db: Session) -> tuple[float, float]:
        query = select(
            func.coalesce(func.sum(case((LedgerEntry.entry_type == 'debit', LedgerEntry.amount), else_=0)), 0),
            func.coalesce(func.sum(case((LedgerEntry.entry_type == 'credit', LedgerEntry.amount), else_=0)), 0),
        )
        debit, credit = db.execute(query).one()
        return float(debit or 0), float(credit or 0)
