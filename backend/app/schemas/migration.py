from __future__ import annotations

from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel


class ImportRowError(BaseModel):
    row_no: int
    sr_no: int | None
    message: str


class StockReconciliationRow(BaseModel):
    item_name: str
    expected_closing: Decimal
    computed_closing: Decimal
    matches: bool


class MigrationReport(BaseModel):
    mode: Literal['dry_run', 'commit']
    source_file: str
    started_at: datetime
    duration_seconds: float
    steel_items_read: int
    steel_items_created: int
    account_ledgers_read: int
    account_ledgers_created: int
    movement_rows_read: int
    movement_rows_imported: int
    movement_rows_skipped_existing: int
    movement_rows_failed: int
    transaction_type_counts: dict[str, int]
    stock_reconciliation: list[StockReconciliationRow]
    reconciliation_ok: bool
    errors: list[ImportRowError]
    log_id: str | None = None


class MigrationRequest(BaseModel):
    file_path: str
    commit: bool = False


class MigrationResponse(BaseModel):
    success: bool = True
    message: str
    data: MigrationReport | None = None
