from __future__ import annotations

from datetime import datetime

import openpyxl
import pytest

from app.services.migration_service import migration_service


def _build_workbook(tmp_path, *, mismatch_stock=False, include_bad_row=False):
    wb = openpyxl.Workbook()
    wb.remove(wb.active)

    steel = wb.create_sheet('STEEL MANAGMENT')
    steel.append(['SR.NO', 'Name', 'STEEL'])
    steel.append([1, 'R.K Steel', '6mm Round'])
    steel.append([2, 'R.K Steel', 'Binding Wire'])

    ledger = wb.create_sheet('ACC LEDGER')
    ledger.append(['ACC NO#', 'DATE', 'ACCOUNT TITLE', 'ADDRESS'])
    ledger.append(['ACC-1', datetime(2024, 1, 1), 'TEST STEEL TRADERS', 'Test Address'])

    sp = wb.create_sheet('SALE PURCHASE')
    sp.append(['SrNO', 'DATE', 'VEHICLE', 'NAME', 'SIZE', 'TRN TYPE', 'WEIGHT'])
    sp.append([1, datetime(2024, 1, 1), None, 'opening stock', '6mm Round', 'PURCHASE', 1000])
    sp.append([2, datetime(2024, 1, 2), 'TRK-1', 'Ali Traders', '6mm Round', 'SALE', 300])
    sp.append([3, datetime(2024, 1, 3), 'TRK-2', 'Umar SB', 'Binding Wire', 'B.W PURCHASE', 500])
    sp.append([4, datetime(2024, 1, 4), 'TRK-2', 'Umar SB', 'Binding Wire', 'B.W SALE', 120])
    # Duplicate SrNO, distinct real row (matches the confirmed real-workbook quirk).
    sp.append([2, datetime(2024, 1, 5), 'TRK-3', 'Zafar SB', '6mm Round', 'SALE', 50])
    if include_bad_row:
        sp.append([6, datetime(2024, 1, 6), None, 'Bad Row', '6mm Round', 'SALE', 'not-a-number'])

    stock = wb.create_sheet('STOCK')
    stock.append(['Name', 'STEEL', 'PURCHASE', 'SALE', 'B.W PURCHASE', 'B.W SALE', 'WT.W PURCHASE', 'Wt.W SALE', 'RECON - IN', 'RECON - OUT', 'TOTAL STOCK'])
    # 6mm Round: 1000 purchase - 300 - 50 sale = 650 (correct)
    round_total = 400 if mismatch_stock else 650
    stock.append(['R.K Steel', '6mm Round', 1000, 350, 0, 0, 0, 0, 0, 0, round_total])
    # Binding Wire: 500 - 120 = 380
    stock.append(['R.K Steel', 'Binding Wire', 0, 0, 500, 120, 0, 0, 0, 0, 380])

    path = tmp_path / 'legacy_test.xlsx'
    wb.save(path)
    return str(path)


def test_dry_run_reconciles_and_makes_no_writes(db_session, tmp_path):
    file_path = _build_workbook(tmp_path)
    report = migration_service.import_legacy_workbook(db_session, file_path, commit=False)

    assert report.mode == 'dry_run'
    assert report.movement_rows_read == 5
    assert report.movement_rows_failed == 0
    assert report.movement_rows_skipped_existing == 0
    assert report.movement_rows_imported == 5
    assert report.steel_items_created == 2
    assert report.account_ledgers_created == 1
    assert report.reconciliation_ok is True
    for row in report.stock_reconciliation:
        assert row.matches is True

    from sqlalchemy import select
    from app.models.accounting import StockTransaction
    from app.models.steel import SteelItem

    assert db_session.scalars(select(StockTransaction)).first() is None
    assert db_session.scalars(select(SteelItem)).first() is None


def test_commit_writes_stock_transactions_and_master_data(db_session, tmp_path):
    file_path = _build_workbook(tmp_path)
    report = migration_service.import_legacy_workbook(db_session, file_path, commit=True)

    assert report.mode == 'commit'
    assert report.movement_rows_imported == 5

    from sqlalchemy import select
    from app.models.accounting import StockTransaction
    from app.models.steel import SteelItem
    from app.models.accounting import AccountLedger

    transactions = list(db_session.scalars(select(StockTransaction)))
    assert len(transactions) == 5
    assert {t.legacy_row_no for t in transactions} == {2, 3, 4, 5, 6}

    items = {item.name: item for item in db_session.scalars(select(SteelItem))}
    assert set(items) == {'6mm Round', 'Binding Wire'}
    assert all(t.steel_item_id is not None for t in transactions)

    ledgers = list(db_session.scalars(select(AccountLedger)))
    assert any(l.legacy_account_no == 'ACC-1' for l in ledgers)


def test_commit_is_idempotent_on_rerun(db_session, tmp_path):
    file_path = _build_workbook(tmp_path)
    migration_service.import_legacy_workbook(db_session, file_path, commit=True)

    second_report = migration_service.import_legacy_workbook(db_session, file_path, commit=True)
    assert second_report.movement_rows_skipped_existing == 5
    assert second_report.movement_rows_imported == 0
    assert second_report.steel_items_created == 0
    assert second_report.account_ledgers_created == 0

    from sqlalchemy import select, func
    from app.models.accounting import StockTransaction

    total = db_session.scalar(select(func.count()).select_from(StockTransaction))
    assert total == 5


def test_invalid_rows_are_reported_and_excluded(db_session, tmp_path):
    file_path = _build_workbook(tmp_path, include_bad_row=True)
    report = migration_service.import_legacy_workbook(db_session, file_path, commit=False)

    assert report.movement_rows_read == 5
    assert report.movement_rows_failed == 1
    assert report.errors[0].message.startswith('Invalid WEIGHT')
    assert report.errors[0].row_no == 7


def test_reconciliation_mismatch_is_detected(db_session, tmp_path):
    file_path = _build_workbook(tmp_path, mismatch_stock=True)
    report = migration_service.import_legacy_workbook(db_session, file_path, commit=False)

    assert report.reconciliation_ok is False
    round_row = next(r for r in report.stock_reconciliation if r.item_name == '6mm Round')
    assert round_row.matches is False
    assert float(round_row.computed_closing) == 650.0
    assert float(round_row.expected_closing) == 400.0


def test_missing_file_raises(db_session):
    with pytest.raises(FileNotFoundError):
        migration_service.import_legacy_workbook(db_session, '/nonexistent/path.xlsx', commit=False)
