from __future__ import annotations

from collections.abc import Iterable
from datetime import datetime

from sqlalchemy import case, func, select
from sqlalchemy.orm import Session

from app.models.accounting import AccountLedger, FinancialDocument, FinancialDocumentLine, LedgerEntry, StockTransaction


class AccountingRepository:
    def list_ledgers(self, db: Session, *, search: str | None = None) -> list[AccountLedger]:
        query = select(AccountLedger)
        if search:
            query = query.where(func.lower(AccountLedger.name).like(f'%{search.lower()}%'))
        return list(db.scalars(query.order_by(AccountLedger.name.asc())).all())

    def get_ledger(self, db: Session, item_id: str) -> AccountLedger | None:
        return db.get(AccountLedger, item_id)

    def add_ledger(self, db: Session, ledger: AccountLedger) -> AccountLedger:
        db.add(ledger)
        db.flush()
        return ledger

    def list_documents(
        self,
        db: Session,
        document_type: str | None = None,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
        search: str | None = None,
        steel_item_id: str | None = None,
        status: str | None = None,
        page: int = 1,
        size: int = 20,
    ) -> tuple[list[FinancialDocument], int]:
        conditions = []
        if document_type:
            conditions.append(FinancialDocument.document_type == document_type)
        if date_from is not None:
            conditions.append(FinancialDocument.document_date >= date_from)
        if date_to is not None:
            conditions.append(FinancialDocument.document_date <= date_to)
        if status:
            conditions.append(FinancialDocument.status == status)
        if search:
            like = f'%{search.lower()}%'
            conditions.append(
                func.lower(FinancialDocument.document_no).like(like)
                | func.lower(func.coalesce(FinancialDocument.party_name, '')).like(like)
            )

        if steel_item_id:
            matching_ids = select(FinancialDocumentLine.document_id).where(
                FinancialDocumentLine.steel_item_id == steel_item_id
            ).distinct()
            conditions.append(FinancialDocument.id.in_(matching_ids))

        count_query = select(func.count()).select_from(FinancialDocument).where(*conditions)
        total = db.scalar(count_query) or 0

        query = (
            select(FinancialDocument)
            .where(*conditions)
            .order_by(FinancialDocument.document_date.desc(), FinancialDocument.created_at.desc())
            .offset((page - 1) * size)
            .limit(size)
        )
        items = list(db.scalars(query).all())
        return items, int(total)

    def get_document(self, db: Session, document_id: str) -> FinancialDocument | None:
        return db.get(FinancialDocument, document_id)

    def add_document(self, db: Session, document: FinancialDocument) -> FinancialDocument:
        db.add(document)
        db.flush()
        return document

    def add_stock_transactions(self, db: Session, transactions: Iterable[StockTransaction]) -> None:
        db.add_all(list(transactions))
        db.flush()

    def add_ledger_entries(self, db: Session, entries: Iterable[LedgerEntry]) -> None:
        db.add_all(list(entries))
        db.flush()

    def stock_transactions_for_document(self, db: Session, document_id: str) -> list[StockTransaction]:
        query = select(StockTransaction).where(StockTransaction.document_id == document_id)
        return list(db.scalars(query).all())

    def ledger_entries_for_document(self, db: Session, document_id: str) -> list[LedgerEntry]:
        query = select(LedgerEntry).where(LedgerEntry.document_id == document_id)
        return list(db.scalars(query).all())

    def stock_on_hand(self, db: Session, steel_item_id: str | None = None) -> float:
        signed_quantity = case(
            (StockTransaction.direction == 'in', StockTransaction.quantity_kg),
            else_=-StockTransaction.quantity_kg,
        )
        query = select(func.coalesce(func.sum(signed_quantity), 0))
        if steel_item_id:
            query = query.where(StockTransaction.steel_item_id == steel_item_id)
        return float(db.scalar(query) or 0)

    def stock_history(
        self,
        db: Session,
        steel_item_id: str | None = None,
        *,
        document_type: str | None = None,
    ) -> list[StockTransaction]:
        query = select(StockTransaction)
        if steel_item_id:
            query = query.where(StockTransaction.steel_item_id == steel_item_id)
        if document_type:
            query = query.where(StockTransaction.document_type == document_type)
        return list(db.scalars(query.order_by(StockTransaction.transaction_date.desc())).all())

    def ledger_entries(self, db: Session, ledger_id: str | None = None) -> list[LedgerEntry]:
        query = select(LedgerEntry)
        if ledger_id:
            query = query.where(LedgerEntry.account_ledger_id == ledger_id)
        return list(db.scalars(query.order_by(LedgerEntry.created_at.desc())).all())