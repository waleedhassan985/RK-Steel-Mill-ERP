from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _seed_accounts(client, headers) -> tuple[str, str, str, str]:
    customer = client.post('/api/v1/customers', json={'name': 'Report Customer', 'mobile': '+92 300 1111111'}, headers=headers)
    supplier = client.post('/api/v1/suppliers', json={'name': 'Report Supplier', 'mobile': '+92 310 1111111'}, headers=headers)
    assert customer.status_code == 201
    assert supplier.status_code == 201
    customer_id = customer.json()['data']['id']
    supplier_id = supplier.json()['data']['id']

    ledgers = client.get('/api/v1/account-ledgers', headers=headers).json()['data']
    customer_ledger_id = next(item['id'] for item in ledgers if item['customer_id'] == customer_id)
    supplier_ledger_id = next(item['id'] for item in ledgers if item['supplier_id'] == supplier_id)
    return customer_id, supplier_id, customer_ledger_id, supplier_ledger_id


def _seed_stock(client, headers, quantity: float = 1000) -> None:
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


def test_sale_creates_receivable_and_receipt_settles_it(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, _, customer_ledger_id, _ = _seed_accounts(client, headers)
    _seed_stock(client, headers)

    sale = client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 10, 'rate': 100, 'amount': 1000}],
        },
        headers=headers,
    )
    assert sale.status_code == 201

    receivables = client.get('/api/v1/accounting/receivables', headers=headers)
    assert receivables.status_code == 200
    row = next(r for r in receivables.json()['data'] if r['account_ledger_id'] == customer_ledger_id)
    assert float(row['balance']) == 1000.0

    # Receipt larger than the outstanding receivable is rejected without override.
    over_receipt = client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 1500}],
        },
        headers=headers,
    )
    assert over_receipt.status_code == 400

    receipt = client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 1000}],
        },
        headers=headers,
    )
    assert receipt.status_code == 201

    receivables_after = client.get('/api/v1/accounting/receivables', headers=headers)
    remaining = [r for r in receivables_after.json()['data'] if r['account_ledger_id'] == customer_ledger_id]
    assert remaining == []


def test_purchase_creates_payable_and_payment_settles_it(client, seeded_user) -> None:
    headers = _auth_headers(client)
    _, supplier_id, _, supplier_ledger_id = _seed_accounts(client, headers)

    purchase = client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'supplier_id': supplier_id,
            'account_ledger_id': supplier_ledger_id,
            'party_name': 'Report Supplier',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 10, 'rate': 80, 'amount': 800}],
        },
        headers=headers,
    )
    assert purchase.status_code == 201

    payables = client.get('/api/v1/accounting/payables', headers=headers)
    row = next(r for r in payables.json()['data'] if r['account_ledger_id'] == supplier_ledger_id)
    assert float(row['balance']) == 800.0

    payment = client.post(
        '/api/v1/payments',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': supplier_ledger_id,
            'party_name': 'Report Supplier',
            'payment_method': 'bank',
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 800}],
        },
        headers=headers,
    )
    assert payment.status_code == 201

    bank_book = client.get('/api/v1/accounting/bank-book', headers=headers)
    assert bank_book.status_code == 200
    assert len(bank_book.json()['data']) == 1

    payables_after = client.get('/api/v1/accounting/payables', headers=headers)
    remaining = [r for r in payables_after.json()['data'] if r['account_ledger_id'] == supplier_ledger_id]
    assert remaining == []


def test_voucher_requires_debit_equals_credit(client, seeded_user) -> None:
    headers = _auth_headers(client)
    _, _, customer_ledger_id, _ = _seed_accounts(client, headers)

    unbalanced = client.post(
        '/api/v1/vouchers',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [
                {'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 500},
                {'line_no': 2, 'quantity_kg': 0, 'rate': 0, 'amount': 300},
            ],
        },
        headers=headers,
    )
    assert unbalanced.status_code == 400

    balanced = client.post(
        '/api/v1/vouchers',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [
                {'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 500},
                {'line_no': 2, 'quantity_kg': 0, 'rate': 0, 'amount': 500},
            ],
        },
        headers=headers,
    )
    assert balanced.status_code == 201


def test_trial_balance_and_reconciliation_stay_balanced(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, supplier_id, customer_ledger_id, supplier_ledger_id = _seed_accounts(client, headers)

    client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'supplier_id': supplier_id,
            'account_ledger_id': supplier_ledger_id,
            'party_name': 'Report Supplier',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 50, 'rate': 80, 'amount': 4000}],
        },
        headers=headers,
    )
    client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 20, 'rate': 100, 'amount': 2000}],
        },
        headers=headers,
    )

    trial_balance = client.get('/api/v1/accounting/trial-balance', headers=headers)
    assert trial_balance.status_code == 200
    rows = trial_balance.json()['data']
    total_debit = sum(float(r['total_debit']) for r in rows)
    total_credit = sum(float(r['total_credit']) for r in rows)
    assert total_debit == total_credit

    reconciliation = client.get('/api/v1/accounting/reconciliation', headers=headers)
    assert reconciliation.status_code == 200
    body = reconciliation.json()['data']
    assert body['is_balanced'] is True
    assert float(body['difference']) == 0.0


def test_ledger_statement_running_balance(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, _, customer_ledger_id, _ = _seed_accounts(client, headers)
    _seed_stock(client, headers)

    sale = client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'customer_id': customer_id,
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'rate': 100, 'amount': 500}],
        },
        headers=headers,
    )
    assert sale.status_code == 201
    receipt = client.post(
        '/api/v1/receipts',
        json={
            'document_date': '2026-07-17T00:00:00Z',
            'account_ledger_id': customer_ledger_id,
            'party_name': 'Report Customer',
            'lines': [{'line_no': 1, 'quantity_kg': 0, 'rate': 0, 'amount': 200}],
        },
        headers=headers,
    )
    assert receipt.status_code == 201

    statement = client.get(f'/api/v1/accounting/ledger-statement/{customer_ledger_id}', headers=headers)
    assert statement.status_code == 200
    body = statement.json()['data']
    assert float(body['closing_balance']) == 300.0
    assert len(body['lines']) == 2
    assert float(body['lines'][-1]['running_balance']) == 300.0


def test_sub_account_parent_link(client, seeded_user) -> None:
    headers = _auth_headers(client)
    _, _, customer_ledger_id, _ = _seed_accounts(client, headers)

    sub_account = client.post(
        '/api/v1/account-ledgers',
        json={'name': 'Report Customer - Site B', 'category': 'customer', 'parent_account_id': customer_ledger_id},
        headers=headers,
    )
    assert sub_account.status_code == 201
    assert sub_account.json()['data']['parent_account_id'] == customer_ledger_id
