"""CLI entry point for the Phase 9 legacy-workbook migration.

Usage:
    python3 scripts/migrate_legacy_workbook.py <path-to-xlsm>              # dry run (default, no writes)
    python3 scripts/migrate_legacy_workbook.py <path-to-xlsm> --commit     # actually writes to the database

Run from the backend/ directory so the app package resolves.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.db.session import SessionLocal
from app.services.migration_service import migration_service


def main() -> None:
    parser = argparse.ArgumentParser(description='Import the legacy MiniSoft workbook into the ERP database.')
    parser.add_argument('file_path', help='Path to the .xlsm workbook')
    parser.add_argument('--commit', action='store_true', help='Actually write to the database (default: dry run)')
    args = parser.parse_args()

    db = SessionLocal()
    try:
        report = migration_service.import_legacy_workbook(db, args.file_path, commit=args.commit)
    finally:
        db.close()

    print(json.dumps(report.model_dump(mode='json'), indent=2))

    print('\n--- Summary ---')
    print(f'Mode: {report.mode}')
    print(f'Movement rows read: {report.movement_rows_read}')
    print(f'Movement rows imported: {report.movement_rows_imported}')
    print(f'Movement rows skipped (already imported): {report.movement_rows_skipped_existing}')
    print(f'Movement rows failed validation: {report.movement_rows_failed}')
    print(f'Steel items to create: {report.steel_items_created} (of {report.steel_items_read} read)')
    print(f'Account ledgers to create: {report.account_ledgers_created} (of {report.account_ledgers_read} read)')
    print(f'Stock reconciliation OK: {report.reconciliation_ok}')
    for row in report.stock_reconciliation:
        status = 'OK' if row.matches else 'MISMATCH'
        print(f'  [{status}] {row.item_name}: expected={row.expected_closing} computed={row.computed_closing}')

    if not report.reconciliation_ok or report.movement_rows_failed:
        print('\nWARNING: reconciliation mismatches or row failures found. Review before committing.')
        sys.exit(1)


if __name__ == '__main__':
    main()
