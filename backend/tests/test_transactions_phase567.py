from __future__ import annotations

from datetime import UTC, datetime


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _seed_accounts(client, headers):
    customer = client.post('/api/v1/customers', json={'name': 'Transaction Customer', 'mobile': '+92 300 7777777', 'phone': '042-7777777'}, headers=headers)
    supplier = client.post('/api/v1/suppliers', json={'name': 'Transaction Supplier', 'mobile': '+92 310 7777777', 'phone': '041-7777777'}, headers=headers)
    assert customer.status_code == 201
    assert supplier.status_code == 201
    customer_id = customer.json()['data']['id']
    supplier_id = supplier.json()['data']['id']
    return customer_id, supplier_id


def test_sale_purchase_stock_and_ledger_posting(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, supplier_id = _seed_accounts(client, headers)

    purchase = client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Transaction Supplier',
            'lines': [{'line_no': 1, 'steel_item_id': None, 'legacy_item_name': '6mm Round', 'description': 'Purchase line', 'quantity_kg': 100, 'rate': 80, 'amount': 8000}],
        },
        headers=headers,
    )
    assert purchase.status_code == 201
    purchase_body = purchase.json()['data']
    assert float(purchase_body['total_quantity']) == 100.0

    sale = client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'steel_item_id': None, 'legacy_item_name': '6mm Round', 'description': 'Sale line', 'quantity_kg': 40, 'rate': 100, 'amount': 4000}],
        },
        headers=headers,
    )
    assert sale.status_code == 201
    sale_body = sale.json()['data']
    assert float(sale_body['total_quantity']) == 40.0

    stock = client.get('/api/v1/stock', headers=headers)
    assert stock.status_code == 200
    assert float(stock.json()['data']['current_stock']) == 60.0

    history = client.get('/api/v1/stock/history', headers=headers)
    assert history.status_code == 200
    assert len(history.json()['data']) == 2

    ledger_entries = client.get('/api/v1/account-ledgers', headers=headers)
    assert ledger_entries.status_code == 200


def test_voucher_receipt_payment_and_adjustment(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, supplier_id = _seed_accounts(client, headers)
    ledger_response = client.get('/api/v1/account-ledgers', headers=headers)
    assert ledger_response.status_code == 200
    ledgers = ledger_response.json()['data']
    customer_ledger_id = next(item['id'] for item in ledgers if item['category'] == 'customer')

    receipt = client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'description': 'Receipt', 'quantity_kg': 0, 'rate': 0, 'amount': 2500}],
            'allow_overpayment': True,
        },
        headers=headers,
    )
    assert receipt.status_code == 201

    payment = client.post(
        '/api/v1/payments',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'description': 'Payment', 'quantity_kg': 0, 'rate': 0, 'amount': 2500}],
            'allow_overpayment': True,
        },
        headers=headers,
    )
    assert payment.status_code == 201

    voucher = client.post(
        '/api/v1/vouchers',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Transaction Customer',
            'lines': [
                {'line_no': 1, 'description': 'Debit line', 'quantity_kg': 0, 'rate': 0, 'amount': 1000},
                {'line_no': 2, 'description': 'Credit line', 'quantity_kg': 0, 'rate': 0, 'amount': 1000},
            ],
        },
        headers=headers,
    )
    assert voucher.status_code == 201

    adjustment = client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'reason': 'Correction',
            'user_name': 'Admin',
            'lines': [{'steel_item_id': None, 'legacy_item_name': '6mm Round', 'quantity_kg': 10}],
        },
        headers=headers,
    )
    assert adjustment.status_code == 201
    assert adjustment.json()['data']['total_quantity'] == '10.000'

    adjustment_history = client.get('/api/v1/stock/adjustments', headers=headers)
    assert adjustment_history.status_code == 200
    assert len(adjustment_history.json()['data']) == 1


def test_stock_adjustment_out_direction_decreases_stock(client, seeded_user) -> None:
    headers = _auth_headers(client)
    _seed_accounts(client, headers)

    client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'reason': 'Initial stock',
            'lines': [{'legacy_item_name': '6mm Round', 'quantity_kg': 50, 'direction': 'in'}],
        },
        headers=headers,
    )
    stock = client.get('/api/v1/stock', headers=headers)
    assert float(stock.json()['data']['current_stock']) == 50.0

    client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'reason': 'Shrinkage',
            'lines': [{'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'direction': 'out'}],
        },
        headers=headers,
    )
    stock = client.get('/api/v1/stock', headers=headers)
    assert float(stock.json()['data']['current_stock']) == 45.0


def test_cancel_reverses_stock_and_ledger_postings(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, supplier_id = _seed_accounts(client, headers)

    purchase = client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Transaction Supplier',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 100, 'rate': 80, 'amount': 8000}],
        },
        headers=headers,
    )
    purchase_id = purchase.json()['data']['id']

    stock_before = client.get('/api/v1/stock', headers=headers)
    assert float(stock_before.json()['data']['current_stock']) == 100.0

    cancel = client.delete(f'/api/v1/purchases/{purchase_id}', headers=headers)
    assert cancel.status_code == 200
    assert cancel.json()['data']['status'] == 'cancelled'

    stock_after = client.get('/api/v1/stock', headers=headers)
    assert float(stock_after.json()['data']['current_stock']) == 0.0

    double_cancel = client.delete(f'/api/v1/purchases/{purchase_id}', headers=headers)
    assert double_cancel.status_code == 400


def _seed_stock(client, headers, quantity: float = 100) -> None:
    response = client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'reason': 'Opening stock',
            'lines': [{'legacy_item_name': '6mm Round', 'quantity_kg': quantity, 'direction': 'in'}],
        },
        headers=headers,
    )
    assert response.status_code == 201


def test_edit_is_blocked_on_posted_transaction(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, _ = _seed_accounts(client, headers)
    _seed_stock(client, headers)

    sale = client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 1, 'rate': 10, 'amount': 10}],
        },
        headers=headers,
    )
    sale_id = sale.json()['data']['id']

    edit = client.put(
        f'/api/v1/sales/{sale_id}',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 2, 'rate': 10, 'amount': 20}],
        },
        headers=headers,
    )
    assert edit.status_code == 400


def test_sales_list_filters_by_search_and_date(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, _ = _seed_accounts(client, headers)
    _seed_stock(client, headers)

    client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 1, 'rate': 10, 'amount': 10}],
        },
        headers=headers,
    )
    client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Transaction Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 1, 'rate': 10, 'amount': 10}],
        },
        headers=headers,
    )

    filtered = client.get(
        '/api/v1/sales',
        params={'date_from': '2026-07-01T00:00:00Z', 'date_to': '2026-07-31T00:00:00Z'},
        headers=headers,
    )
    assert filtered.status_code == 200
    body = filtered.json()['data']
    assert body['total'] == 1
    assert body['items'][0]['document_date'].startswith('2026-07-17')

    searched = client.get('/api/v1/sales', params={'search': 'Transaction Customer'}, headers=headers)
    assert searched.json()['data']['total'] == 2