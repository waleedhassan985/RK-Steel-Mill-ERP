from __future__ import annotations

from datetime import UTC, datetime


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _create_steel_item(client, headers, *, code: str, reorder_level: float = 0) -> str:
    response = client.post(
        '/api/v1/steel',
        json={'code': code, 'name': f'{code} item', 'unit': 'KG', 'reorder_level': reorder_level},
        headers=headers,
    )
    assert response.status_code == 201
    return response.json()['data']['id']


def _adjust_stock(client, headers, *, steel_item_id: str, quantity_kg: float, direction: str = 'in') -> None:
    response = client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': datetime.now(tz=UTC).isoformat(),
            'reason': 'Seed stock',
            'lines': [{'steel_item_id': steel_item_id, 'quantity_kg': quantity_kg, 'direction': direction}],
        },
        headers=headers,
    )
    assert response.status_code == 201


def test_current_stock_reports_status_by_reorder_level(client, seeded_user) -> None:
    headers = _auth_headers(client)
    healthy_item = _create_steel_item(client, headers, code='HEALTHY-1', reorder_level=50)
    low_item = _create_steel_item(client, headers, code='LOW-1', reorder_level=50)
    critical_item = _create_steel_item(client, headers, code='CRIT-1', reorder_level=50)

    _adjust_stock(client, headers, steel_item_id=healthy_item, quantity_kg=200)
    _adjust_stock(client, headers, steel_item_id=low_item, quantity_kg=30)
    # critical_item gets no stock at all -> qty stays 0

    response = client.get('/api/v1/inventory/current-stock', headers=headers)
    assert response.status_code == 200
    by_id = {row['steel_item_id']: row for row in response.json()['data']}

    assert by_id[healthy_item]['status'] == 'HEALTHY'
    assert by_id[low_item]['status'] == 'LOW'
    assert by_id[critical_item]['status'] == 'CRITICAL'
    assert float(by_id[healthy_item]['current_qty']) == 200.0


def test_stock_aging_classifies_no_movement_and_fresh(client, seeded_user) -> None:
    headers = _auth_headers(client)
    moved_item = _create_steel_item(client, headers, code='AGE-MOVED')
    untouched_item = _create_steel_item(client, headers, code='AGE-UNTOUCHED')

    _adjust_stock(client, headers, steel_item_id=moved_item, quantity_kg=10)

    response = client.get('/api/v1/inventory/stock-aging', headers=headers)
    assert response.status_code == 200
    by_id = {row['steel_item_id']: row for row in response.json()['data']}

    assert by_id[moved_item]['aging_category'] == 'FRESH'
    assert by_id[moved_item]['days_since_movement'] == 0
    assert by_id[untouched_item]['aging_category'] == 'NO_MOVEMENT'
    assert by_id[untouched_item]['last_movement_date'] is None


def test_movement_analysis_totals_inward_and_outward(client, seeded_user) -> None:
    headers = _auth_headers(client)
    item_id = _create_steel_item(client, headers, code='MOVE-1')

    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=100, direction='in')
    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=40, direction='out')

    response = client.get('/api/v1/inventory/movement-analysis', params={'steel_item_id': item_id, 'days': 30}, headers=headers)
    assert response.status_code == 200
    data = response.json()['data']
    assert float(data['total_inward']) == 100.0
    assert float(data['total_outward']) == 40.0
    assert data['period_days'] == 30


def test_physical_count_creates_adjustment_for_variance_only(client, seeded_user) -> None:
    headers = _auth_headers(client)
    variance_item = _create_steel_item(client, headers, code='PC-VAR')
    exact_item = _create_steel_item(client, headers, code='PC-EXACT')

    _adjust_stock(client, headers, steel_item_id=variance_item, quantity_kg=100)
    _adjust_stock(client, headers, steel_item_id=exact_item, quantity_kg=50)

    response = client.post(
        '/api/v1/inventory/physical-count',
        json={
            'count_date': '2026-07-17T00:00:00Z',
            'items': [
                {'steel_item_id': variance_item, 'physical_qty': 90, 'reason_variance': 'Shrinkage'},
                {'steel_item_id': exact_item, 'physical_qty': 50},
            ],
        },
        headers=headers,
    )
    assert response.status_code == 201
    body = response.json()['data']
    assert body['document_id'] is not None

    lines_by_item = {line['steel_item_id']: line for line in body['lines']}
    assert float(lines_by_item[variance_item]['variance']) == -10.0
    assert float(lines_by_item[exact_item]['variance']) == 0.0

    stock = client.get('/api/v1/stock', params={'steel_item_id': variance_item}, headers=headers)
    assert float(stock.json()['data']['current_stock']) == 90.0


def test_physical_count_with_no_variance_skips_adjustment(client, seeded_user) -> None:
    headers = _auth_headers(client)
    item_id = _create_steel_item(client, headers, code='PC-NOOP')
    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=25)

    response = client.post(
        '/api/v1/inventory/physical-count',
        json={'count_date': '2026-07-17T00:00:00Z', 'items': [{'steel_item_id': item_id, 'physical_qty': 25}]},
        headers=headers,
    )
    assert response.status_code == 201
    assert response.json()['data']['document_id'] is None


def test_ledger_snapshot_generation_and_listing(client, seeded_user) -> None:
    headers = _auth_headers(client)
    item_id = _create_steel_item(client, headers, code='LEDGER-1')
    _adjust_stock(client, headers, steel_item_id=item_id, quantity_kg=75)

    today = datetime.now(tz=UTC).date().isoformat()
    generate = client.post('/api/v1/inventory/ledger-snapshot', params={'ledger_date': today}, headers=headers)
    assert generate.status_code == 201
    snapshot = next(row for row in generate.json()['data'] if row['steel_item_id'] == item_id)
    assert float(snapshot['closing_balance']) == 75.0

    listed = client.get('/api/v1/inventory/stock-ledger', params={'steel_item_id': item_id}, headers=headers)
    assert listed.status_code == 200
    assert len(listed.json()['data']) == 1

    # Re-running the same day is idempotent (upsert), not a duplicate row.
    regenerate = client.post('/api/v1/inventory/ledger-snapshot', params={'ledger_date': today}, headers=headers)
    assert regenerate.status_code == 201
    listed_again = client.get('/api/v1/inventory/stock-ledger', params={'steel_item_id': item_id}, headers=headers)
    assert len(listed_again.json()['data']) == 1
