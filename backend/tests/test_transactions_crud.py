from __future__ import annotations

from datetime import UTC, datetime


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _seed_ledger(client, headers) -> str:
    customer = client.post('/api/v1/customers', json={'name': 'CRUD Party', 'mobile': '+92 300 5555555'}, headers=headers)
    assert customer.status_code == 201
    customer_id = customer.json()['data']['id']
    ledgers = client.get('/api/v1/account-ledgers', headers=headers).json()['data']
    return next(item['id'] for item in ledgers if item['customer_id'] == customer_id)


def test_sale_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer = client.post('/api/v1/customers', json={'name': 'Sale CRUD Party', 'mobile': '+92 300 4444444'}, headers=headers)
    customer_id = customer.json()['data']['id']
    steel = client.post('/api/v1/steel', json={'code': 'SALE-CRUD-1', 'name': 'SALE-CRUD-1 item', 'unit': 'KG'}, headers=headers)
    steel_id = steel.json()['data']['id']
    client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': datetime.now(tz=UTC).isoformat(),
            'reason': 'Seed',
            'lines': [{'steel_item_id': steel_id, 'quantity_kg': 100, 'direction': 'in'}],
        },
        headers=headers,
    )

    create = client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Sale CRUD Party',
            'lines': [{'line_no': 1, 'steel_item_id': steel_id, 'quantity_kg': 5, 'rate': 10, 'amount': 50}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/sales/{document_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['status'] == 'posted'

    cancel = client.delete(f'/api/v1/sales/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_receipt_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'allow_overpayment': True,
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 100}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/receipts/{document_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['status'] == 'posted'

    cancel = client.delete(f'/api/v1/receipts/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_payment_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/payments',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'allow_overpayment': True,
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 50}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/payments/{document_id}', headers=headers)
    assert get_response.status_code == 200

    cancel = client.delete(f'/api/v1/payments/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_voucher_get_and_cancel(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/vouchers',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'lines': [
                {'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 200},
                {'line_no': 2, 'quantity_kg': 0, 'rate': 0, 'amount': 200},
            ],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/vouchers/{document_id}', headers=headers)
    assert get_response.status_code == 200

    cancel = client.delete(f'/api/v1/vouchers/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_purchase_edit_is_blocked(client, seeded_user) -> None:
    headers = _auth_headers(client)
    supplier = client.post('/api/v1/suppliers', json={'name': 'Block Edit Supplier', 'mobile': '+92 310 9999999'}, headers=headers)
    supplier_id = supplier.json()['data']['id']

    create = client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Block Edit Supplier',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 1, 'rate': 10, 'amount': 10}],
        },
        headers=headers,
    )
    document_id = create.json()['data']['id']

    edit = client.put(
        f'/api/v1/purchases/{document_id}',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Block Edit Supplier',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 2, 'rate': 10, 'amount': 20}],
        },
        headers=headers,
    )
    assert edit.status_code == 400


def test_challan_full_crud(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    listed_before = client.get('/api/v1/challans', headers=headers)
    assert listed_before.status_code == 200
    assert listed_before.json()['data']['total'] == 0

    create = client.post(
        '/api/v1/challans',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'vehicle_no': 'TRK-9',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'rate': 0, 'amount': 0}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/challans/{document_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['vehicle_no'] == 'TRK-9'

    listed_after = client.get('/api/v1/challans', headers=headers)
    assert listed_after.json()['data']['total'] == 1

    cancel = client.delete(f'/api/v1/challans/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_receiving_full_crud(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)

    create = client.post(
        '/api/v1/receiving',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'rate': 0, 'amount': 0}],
        },
        headers=headers,
    )
    assert create.status_code == 201
    document_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/receiving/{document_id}', headers=headers)
    assert get_response.status_code == 200

    cancel = client.delete(f'/api/v1/receiving/{document_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'


def test_inventory_movement_series_and_velocity_ranking(client, seeded_user) -> None:
    headers = _auth_headers(client)
    steel = client.post('/api/v1/steel', json={'code': 'MV-1', 'name': 'MV-1 item', 'unit': 'KG'}, headers=headers)
    steel_id = steel.json()['data']['id']
    client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': datetime.now(tz=UTC).isoformat(),
            'reason': 'Seed',
            'lines': [{'steel_item_id': steel_id, 'quantity_kg': 10, 'direction': 'in'}],
        },
        headers=headers,
    )

    series = client.get('/api/v1/inventory/movement-series', params={'steel_item_id': steel_id}, headers=headers)
    assert series.status_code == 200
    assert len(series.json()['data']) >= 1

    ranking = client.get('/api/v1/inventory/velocity-ranking', headers=headers)
    assert ranking.status_code == 200


def test_accounting_cash_book_and_credit_book(client, seeded_user) -> None:
    headers = _auth_headers(client)
    ledger_id = _seed_ledger(client, headers)
    client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'account_ledger_id': ledger_id,
            'party_name': 'CRUD Party',
            'allow_overpayment': True,
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 75}],
        },
        headers=headers,
    )

    cash_book = client.get('/api/v1/accounting/cash-book', headers=headers)
    assert cash_book.status_code == 200
    assert len(cash_book.json()['data']) == 1

    credit_book = client.get('/api/v1/accounting/credit-book', headers=headers)
    assert credit_book.status_code == 200
    assert len(credit_book.json()['data']) == 1
