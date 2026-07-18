"""Phase 10 performance tests, targeting guide.md NFR-002: "Common list/search
screens should respond within 2 seconds for at least 100,000 transaction rows."

These run against the test suite's in-memory SQLite database, which is not a
timing stand-in for production Postgres (no network round-trip, different
query planner). What this validates is that query code has no obvious
algorithmic problem — missing index, N+1 query, full-table scan where an
indexed lookup should apply — that would make it slow regardless of engine.
A production timing benchmark needs to run against real Postgres.
"""

from __future__ import annotations

import time
from datetime import UTC, datetime, timedelta
from decimal import Decimal

from app.models.accounting import FinancialDocument, StockTransaction
from app.models.steel import SteelItem

ROW_COUNT = 100_000
TARGET_SECONDS = 2.0


def _seed_large_dataset(db_session) -> str:
    item = SteelItem(code='PERF-1', name='Performance Test Item', unit='KG')
    db_session.add(item)
    db_session.flush()

    now = datetime.now(tz=UTC)
    base_date = now - timedelta(days=365)
    stock_rows = []
    document_rows = []
    for i in range(ROW_COUNT):
        transaction_date = base_date + timedelta(minutes=i)
        stock_rows.append(
            {
                'id': f'perf-stx-{i:08d}',
                'document_id': None,
                'document_type': 'legacy_import',
                'document_no': f'PERF-{i:08d}',
                'transaction_type': 'SALE' if i % 2 else 'PURCHASE',
                'transaction_date': transaction_date,
                'steel_item_id': item.id,
                'legacy_item_name': item.name,
                'party_name': f'Party {i % 500}',
                'quantity_kg': Decimal('10.5'),
                'direction': 'out' if i % 2 else 'in',
                'vehicle_no': f'TRK-{i % 100}',
                'description': None,
                'legacy_sr_no': i,
                'legacy_row_no': i,
                'created_at': now,
                'updated_at': now,
            }
        )
        document_rows.append(
            {
                'id': f'perf-doc-{i:08d}',
                'document_type': 'sale' if i % 2 else 'purchase',
                'document_no': f'PERF-DOC-{i:08d}',
                'document_date': transaction_date,
                'status': 'posted',
                'party_name': f'Party {i % 500}',
                'vehicle_no': f'TRK-{i % 100}',
                'total_quantity': Decimal('10.5'),
                'total_amount': Decimal('1050.00'),
                'created_at': now,
                'updated_at': now,
                'is_active': True,
            }
        )
    db_session.bulk_insert_mappings(StockTransaction, stock_rows)
    db_session.bulk_insert_mappings(FinancialDocument, document_rows)
    db_session.commit()
    return item.id


def test_stock_on_hand_query_scales_to_100k_rows(db_session):
    from app.repositories.accounting_repository import AccountingRepository

    item_id = _seed_large_dataset(db_session)
    repo = AccountingRepository()

    start = time.perf_counter()
    balance = repo.stock_on_hand(db_session, steel_item_id=item_id)
    elapsed = time.perf_counter() - start

    assert elapsed < TARGET_SECONDS, f'stock_on_hand took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
    # The seed alternates in/out with equal weight, so the correct answer is
    # exactly 0 — this just confirms the aggregation ran to completion.
    assert balance == 0.0


def test_stock_history_list_query_scales_to_100k_rows(db_session):
    from app.repositories.accounting_repository import AccountingRepository

    item_id = _seed_large_dataset(db_session)
    repo = AccountingRepository()

    start = time.perf_counter()
    history = repo.stock_history(db_session, steel_item_id=item_id)
    elapsed = time.perf_counter() - start

    assert elapsed < TARGET_SECONDS, f'stock_history took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
    assert len(history) == ROW_COUNT


def test_transaction_report_query_scales_to_100k_rows(db_session):
    from app.repositories.reports_repository import ReportsRepository

    _seed_large_dataset(db_session)
    repo = ReportsRepository()

    start = time.perf_counter()
    rows = repo.transaction_rows(db_session, search='Party 1')
    elapsed = time.perf_counter() - start

    assert elapsed < TARGET_SECONDS, f'transaction report query took {elapsed:.2f}s for {ROW_COUNT} rows (target < {TARGET_SECONDS}s)'
    assert len(rows) > 0
