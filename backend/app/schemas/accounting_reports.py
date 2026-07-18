from __future__ import annotations

from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel


class TrialBalanceRow(BaseModel):
    account_ledger_id: str | None
    account_name: str
    category: str | None
    total_debit: Decimal
    total_credit: Decimal
    balance: Decimal


class LedgerStatementLine(BaseModel):
    entry_id: str
    date: datetime
    document_no: str | None
    narration: str | None
    debit: Decimal
    credit: Decimal
    running_balance: Decimal


class LedgerStatementOut(BaseModel):
    account_ledger_id: str
    account_name: str
    opening_balance: Decimal
    closing_balance: Decimal
    lines: list[LedgerStatementLine]


class BookEntryOut(BaseModel):
    entry_id: str
    date: datetime
    document_no: str | None
    account_name: str
    narration: str | None
    debit: Decimal
    credit: Decimal


class OutstandingBalanceRow(BaseModel):
    account_ledger_id: str
    account_name: str
    category: str | None
    balance: Decimal


class ReconciliationResult(BaseModel):
    total_debit: Decimal
    total_credit: Decimal
    is_balanced: bool
    difference: Decimal


class AccountingReportsResponse(BaseModel):
    success: bool = True
    message: str
    data: (
        list[TrialBalanceRow]
        | LedgerStatementOut
        | list[BookEntryOut]
        | list[OutstandingBalanceRow]
        | ReconciliationResult
        | None
    ) = None
