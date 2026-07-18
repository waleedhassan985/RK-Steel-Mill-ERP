from __future__ import annotations

from datetime import datetime
from decimal import Decimal

from fastapi import HTTPException, status as http_status
from sqlalchemy.orm import Session

from app.repositories.accounting_reports_repository import AccountingReportsRepository
from app.repositories.accounting_repository import AccountingRepository
from app.schemas.accounting_reports import (
    BookEntryOut,
    LedgerStatementLine,
    LedgerStatementOut,
    OutstandingBalanceRow,
    ReconciliationResult,
    TrialBalanceRow,
)


class AccountingReportsService:
    def __init__(
        self,
        repository: AccountingReportsRepository | None = None,
        ledger_repository: AccountingRepository | None = None,
    ) -> None:
        self._repository = repository or AccountingReportsRepository()
        self._ledger_repository = ledger_repository or AccountingRepository()

    def trial_balance(self, db: Session) -> list[TrialBalanceRow]:
        rows = self._repository.trial_balance_rows(db)
        return [
            TrialBalanceRow(
                account_ledger_id=account_ledger_id,
                account_name=ledger_name,
                category=category,
                total_debit=Decimal(str(debit)),
                total_credit=Decimal(str(credit)),
                balance=Decimal(str(debit - credit)),
            )
            for account_ledger_id, ledger_name, category, debit, credit in rows
        ]

    def ledger_statement(
        self,
        db: Session,
        account_ledger_id: str,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
    ) -> LedgerStatementOut:
        account = self._ledger_repository.get_ledger(db, account_ledger_id)
        if account is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Account ledger not found.')

        opening = account.opening_balance
        if date_from is not None:
            debit_before, credit_before = self._repository.account_totals(db, account_ledger_id, before=date_from)
            opening = opening + Decimal(str(debit_before)) - Decimal(str(credit_before))

        entries = self._repository.ledger_statement_entries(db, account_ledger_id, date_from=date_from, date_to=date_to)
        running = opening
        lines: list[LedgerStatementLine] = []
        for entry in entries:
            debit = entry.amount if entry.entry_type == 'debit' else Decimal('0')
            credit = entry.amount if entry.entry_type == 'credit' else Decimal('0')
            running = running + debit - credit
            lines.append(
                LedgerStatementLine(
                    entry_id=entry.id,
                    date=entry.created_at,
                    document_no=None,
                    narration=entry.narration,
                    debit=debit,
                    credit=credit,
                    running_balance=running,
                )
            )

        return LedgerStatementOut(
            account_ledger_id=account.id,
            account_name=account.name,
            opening_balance=opening,
            closing_balance=running,
            lines=lines,
        )

    def cash_book(self, db: Session, *, date_from: datetime | None = None, date_to: datetime | None = None) -> list[BookEntryOut]:
        return self._book(db, 'Cash', date_from=date_from, date_to=date_to)

    def bank_book(self, db: Session, *, date_from: datetime | None = None, date_to: datetime | None = None) -> list[BookEntryOut]:
        return self._book(db, 'Bank', date_from=date_from, date_to=date_to)

    def _book(self, db: Session, ledger_name: str, *, date_from: datetime | None, date_to: datetime | None) -> list[BookEntryOut]:
        entries = self._repository.book_entries(db, ledger_name, date_from=date_from, date_to=date_to)
        return [
            BookEntryOut(
                entry_id=entry.id,
                date=entry.created_at,
                document_no=None,
                account_name=entry.ledger_name,
                narration=entry.narration,
                debit=entry.amount if entry.entry_type == 'debit' else Decimal('0'),
                credit=entry.amount if entry.entry_type == 'credit' else Decimal('0'),
            )
            for entry in entries
        ]

    def credit_book(self, db: Session, *, date_from: datetime | None = None, date_to: datetime | None = None) -> list[BookEntryOut]:
        entries = self._repository.credit_book_entries(db, date_from=date_from, date_to=date_to)
        return [
            BookEntryOut(
                entry_id=entry.id,
                date=entry.created_at,
                document_no=None,
                account_name=entry.ledger_name,
                narration=entry.narration,
                debit=entry.amount if entry.entry_type == 'debit' else Decimal('0'),
                credit=entry.amount if entry.entry_type == 'credit' else Decimal('0'),
            )
            for entry in entries
        ]

    def outstanding_receivables(self, db: Session) -> list[OutstandingBalanceRow]:
        return self._outstanding(db, category='customer', sign=1)

    def outstanding_payables(self, db: Session) -> list[OutstandingBalanceRow]:
        return self._outstanding(db, category='supplier', sign=-1)

    def _outstanding(self, db: Session, *, category: str, sign: int) -> list[OutstandingBalanceRow]:
        accounts = self._repository.accounts_by_category(db, category)
        rows: list[OutstandingBalanceRow] = []
        for account in accounts:
            debit, credit = self._repository.account_totals(db, account.id)
            net = account.opening_balance + Decimal(str(debit)) - Decimal(str(credit))
            balance = net if sign == 1 else -net
            if balance != 0:
                rows.append(
                    OutstandingBalanceRow(
                        account_ledger_id=account.id,
                        account_name=account.name,
                        category=account.category,
                        balance=balance,
                    )
                )
        rows.sort(key=lambda row: row.balance, reverse=True)
        return rows

    def account_outstanding_balance(self, db: Session, account_ledger_id: str, *, category: str) -> Decimal:
        account = self._ledger_repository.get_ledger(db, account_ledger_id)
        if account is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Account ledger not found.')
        debit, credit = self._repository.account_totals(db, account_ledger_id)
        net = account.opening_balance + Decimal(str(debit)) - Decimal(str(credit))
        return net if category == 'customer' else -net

    def reconciliation(self, db: Session) -> ReconciliationResult:
        debit, credit = self._repository.reconciliation_totals(db)
        difference = Decimal(str(debit)) - Decimal(str(credit))
        return ReconciliationResult(
            total_debit=Decimal(str(debit)),
            total_credit=Decimal(str(credit)),
            is_balanced=difference == 0,
            difference=difference,
        )


accounting_reports_service = AccountingReportsService()
