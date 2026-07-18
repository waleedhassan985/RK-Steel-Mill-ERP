from __future__ import annotations

import json
import re
import time
from collections import Counter, defaultdict
from datetime import UTC, datetime
from decimal import Decimal

import openpyxl
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.accounting import AccountLedger, StockTransaction
from app.models.migration import MigrationLog
from app.models.steel import SteelItem
from app.schemas.migration import ImportRowError, MigrationReport, StockReconciliationRow

# 11_DATABASE_MAPPING.md: confirmed transaction types and stock direction.
DIRECTION_BY_TYPE = {
    'PURCHASE': 'in',
    'SALE': 'out',
    'B.W PURCHASE': 'in',
    'B.W SALE': 'out',
    'WT.W PURCHASE': 'in',
    'WT.W SALE': 'out',
    'Wt.W SALE': 'out',
    'RECON - IN': 'in',
    'RECON - OUT': 'out',
}

# STOCK sheet columns line up with these transaction types, in this order,
# for the closing-stock formula: (purchase + bw_purchase + wtw_purchase +
# recon_in) - (sale + bw_sale + wtw_sale + recon_out).
STOCK_SHEET_INFLOW_TYPES = ('PURCHASE', 'B.W PURCHASE', 'WT.W PURCHASE', 'RECON - IN')
STOCK_SHEET_OUTFLOW_TYPES = ('SALE', 'B.W SALE', 'Wt.W SALE', 'RECON - OUT')


class MigrationService:
    def import_legacy_workbook(
        self,
        db: Session,
        file_path: str,
        *,
        commit: bool,
        actor_id: str | None = None,
    ) -> MigrationReport:
        start = time.monotonic()
        started_at = datetime.now(tz=UTC)
        errors: list[ImportRowError] = []

        workbook = openpyxl.load_workbook(file_path, data_only=True, read_only=True)

        steel_rows = self._read_steel_rows(workbook)
        ledger_rows = self._read_ledger_rows(workbook)
        movement_rows, row_errors = self._read_movement_rows(workbook)
        errors.extend(row_errors)

        existing_items = {item.name: item for item in db.scalars(select(SteelItem)).all()}
        steel_items_created = sum(1 for _sr, name in steel_rows if name not in existing_items)

        existing_account_numbers = {
            ledger.legacy_account_no for ledger in db.scalars(select(AccountLedger)).all() if ledger.legacy_account_no
        }
        account_ledgers_created = sum(1 for acc_no, *_ in ledger_rows if acc_no not in existing_account_numbers)

        existing_row_numbers = {
            row_no for row_no, in db.execute(select(StockTransaction.legacy_row_no).where(StockTransaction.legacy_row_no.is_not(None)))
        }
        to_import = [row for row in movement_rows if row['row_no'] not in existing_row_numbers]
        skipped_existing = len(movement_rows) - len(to_import)

        type_counts = Counter(row['trn_type'] for row in movement_rows)

        computed_totals: dict[str, Decimal] = defaultdict(Decimal)
        for row in movement_rows:
            direction = DIRECTION_BY_TYPE.get(row['trn_type'])
            if direction is None:
                continue
            signed = row['weight'] if direction == 'in' else -row['weight']
            computed_totals[row['item_name']] += signed

        expected_totals = self._read_stock_sheet_totals(workbook)
        reconciliation = []
        reconciliation_ok = True
        for item_name, expected in expected_totals.items():
            # Round to the stock_transactions column precision (3dp) before
            # comparing: summing ~1500+ float weights read from Excel
            # accumulates float-representation noise (e.g. 10655.499999999998
            # instead of 10655.5) that isn't a real reconciliation mismatch.
            computed = round(computed_totals.get(item_name, Decimal('0')), 3)
            matches = computed == round(expected, 3)
            reconciliation_ok = reconciliation_ok and matches
            reconciliation.append(
                StockReconciliationRow(item_name=item_name, expected_closing=expected, computed_closing=computed, matches=matches)
            )

        if commit:
            self._commit_import(db, steel_rows, ledger_rows, to_import, existing_items, actor_id=actor_id)

        duration = time.monotonic() - start
        report = MigrationReport(
            mode='commit' if commit else 'dry_run',
            source_file=file_path,
            started_at=started_at,
            duration_seconds=round(duration, 3),
            steel_items_read=len(steel_rows),
            steel_items_created=steel_items_created,
            account_ledgers_read=len(ledger_rows),
            account_ledgers_created=account_ledgers_created,
            movement_rows_read=len(movement_rows),
            movement_rows_imported=len(to_import),
            movement_rows_skipped_existing=skipped_existing,
            movement_rows_failed=len(errors),
            transaction_type_counts=dict(type_counts),
            stock_reconciliation=reconciliation,
            reconciliation_ok=reconciliation_ok,
            errors=errors[:200],
        )

        log = MigrationLog(
            source_file=file_path,
            mode=report.mode,
            status='success' if reconciliation_ok and not errors else 'failed',
            rows_read=report.movement_rows_read,
            rows_imported=report.movement_rows_imported if commit else 0,
            rows_skipped=report.movement_rows_skipped_existing,
            rows_failed=report.movement_rows_failed,
            duration_seconds=report.duration_seconds,
            details=json.dumps(
                {
                    'transaction_type_counts': report.transaction_type_counts,
                    'reconciliation_ok': reconciliation_ok,
                    'reconciliation': [row.model_dump(mode='json') for row in reconciliation],
                }
            ),
            performed_by=actor_id,
        )
        db.add(log)
        db.commit()
        report.log_id = log.id
        return report

    def _commit_import(
        self,
        db: Session,
        steel_rows: list[tuple[int | None, str]],
        ledger_rows: list[tuple[str | None, str, str | None]],
        to_import: list[dict],
        existing_items: dict[str, SteelItem],
        *,
        actor_id: str | None,
    ) -> None:
        for sr_no, name in steel_rows:
            if name in existing_items:
                continue
            item = SteelItem(
                code=self._slug_code(name, len(existing_items) + 1),
                name=name,
                legacy_sr_no=sr_no,
                unit='KG',
                created_by=actor_id,
                updated_by=actor_id,
            )
            db.add(item)
            db.flush()
            existing_items[name] = item

        existing_account_numbers = {
            ledger.legacy_account_no for ledger in db.scalars(select(AccountLedger)).all() if ledger.legacy_account_no
        }
        for acc_no, title, address in ledger_rows:
            if acc_no in existing_account_numbers:
                continue
            db.add(
                AccountLedger(
                    legacy_account_no=acc_no,
                    name=title,
                    address=address,
                    created_by=actor_id,
                    updated_by=actor_id,
                )
            )
            existing_account_numbers.add(acc_no)
        db.flush()

        for row in to_import:
            direction = DIRECTION_BY_TYPE.get(row['trn_type'])
            if direction is None:
                continue
            steel_item = existing_items.get(row['item_name'])
            db.add(
                StockTransaction(
                    document_id=None,
                    document_type='legacy_import',
                    document_no=f"LEGACY-{row['sr_no']}",
                    transaction_type=row['trn_type'],
                    transaction_date=row['date'],
                    steel_item_id=steel_item.id if steel_item else None,
                    legacy_item_name=row['item_name'],
                    party_name=row['party_name'],
                    quantity_kg=row['weight'],
                    direction=direction,
                    vehicle_no=row['vehicle_no'],
                    description=f"Legacy import: SrNO {row['sr_no']}, workbook row {row['row_no']}",
                    legacy_sr_no=row['sr_no'],
                    legacy_row_no=row['row_no'],
                )
            )
        db.commit()

    def _read_steel_rows(self, workbook) -> list[tuple[int | None, str]]:
        sheet = workbook['STEEL MANAGMENT']
        rows = []
        for row in sheet.iter_rows(min_row=2, values_only=True):
            if not row or row[2] is None:
                continue
            sr_no = int(row[0]) if isinstance(row[0], (int, float)) else None
            rows.append((sr_no, str(row[2]).strip()))
        return rows

    def _read_ledger_rows(self, workbook) -> list[tuple[str | None, str, str | None]]:
        sheet = workbook['ACC LEDGER']
        rows = []
        for row in sheet.iter_rows(min_row=2, values_only=True):
            if not row or row[2] is None:
                continue
            acc_no = str(row[0]).strip() if row[0] else None
            title = str(row[2]).strip()
            address = str(row[3]).strip() if len(row) > 3 and row[3] else None
            rows.append((acc_no, title, address))
        return rows

    def _read_movement_rows(self, workbook) -> tuple[list[dict], list[ImportRowError]]:
        sheet = workbook['SALE PURCHASE']
        rows: list[dict] = []
        errors: list[ImportRowError] = []
        for row_no, row in enumerate(sheet.iter_rows(min_row=2, values_only=True), start=2):
            if not row or all(v is None for v in row):
                continue
            sr_no, date, vehicle, party, item_name, trn_type, weight = row
            if date is None or not hasattr(date, 'year'):
                errors.append(ImportRowError(row_no=row_no, sr_no=sr_no, message='Missing or invalid DATE.'))
                continue
            if item_name is None:
                errors.append(ImportRowError(row_no=row_no, sr_no=sr_no, message='Missing SIZE (item name).'))
                continue
            # Zero-weight rows are real historical rows (a handful exist in
            # the legacy data, e.g. a row with no party and WEIGHT=0) and
            # don't affect stock reconciliation either way — import them
            # rather than dropping history. Only reject negative/non-numeric.
            if not isinstance(weight, (int, float)) or weight < 0:
                errors.append(ImportRowError(row_no=row_no, sr_no=sr_no, message=f'Invalid WEIGHT: {weight!r}.'))
                continue
            trn_type_str = str(trn_type).strip() if trn_type else ''
            if trn_type_str not in DIRECTION_BY_TYPE:
                errors.append(ImportRowError(row_no=row_no, sr_no=sr_no, message=f'Unknown TRN TYPE: {trn_type_str!r}.'))
                continue
            rows.append(
                {
                    'row_no': row_no,
                    'sr_no': int(sr_no) if isinstance(sr_no, (int, float)) else None,
                    'date': date if date.tzinfo else date.replace(tzinfo=UTC),
                    'vehicle_no': str(vehicle).strip() if vehicle else None,
                    'party_name': str(party).strip() if party else None,
                    'item_name': str(item_name).strip(),
                    'trn_type': trn_type_str,
                    'weight': Decimal(str(weight)),
                }
            )
        return rows, errors

    def _read_stock_sheet_totals(self, workbook) -> dict[str, Decimal]:
        sheet = workbook['STOCK']
        totals: dict[str, Decimal] = {}
        for row in sheet.iter_rows(min_row=2, values_only=True):
            if not row or row[1] is None:
                continue
            item_name = str(row[1]).strip()
            total_stock = row[10] if len(row) > 10 else None
            if total_stock is None:
                continue
            totals[item_name] = Decimal(str(total_stock))
        return totals

    def _slug_code(self, name: str, sequence: int) -> str:
        slug = re.sub(r'[^A-Za-z0-9]+', '-', name).strip('-').upper()
        slug = slug[:20] if slug else 'ITEM'
        return f'{slug}-{sequence:03d}'


migration_service = MigrationService()
