from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _seed_accounts(client, headers) -> tuple[str, str]:
    customer = client.post('/api/v1/customers', json={'name': 'Report Buyer', 'mobile': '+92 300 2222222'}, headers=headers)
    supplier = client.post('/api/v1/suppliers', json={'name': 'Report Vendor', 'mobile': '+92 310 2222222'}, headers=headers)
    assert customer.status_code == 201
    assert supplier.status_code == 201
    return customer.json()['data']['id'], supplier.json()['data']['id']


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


def _create_steel_item(client, headers, *, code: str) -> str:
    response = client.post('/api/v1/steel', json={'code': code, 'name': f'{code} item', 'unit': 'KG'}, headers=headers)
    assert response.status_code == 201
    return response.json()['data']['id']


def test_sale_register_flat_and_grouped(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, _ = _seed_accounts(client, headers)
    _seed_stock(client, headers)

    for date, qty, rate in [('2026-01-05T00:00:00Z', 10, 100), ('2026-01-06T00:00:00Z', 5, 100), ('2026-02-01T00:00:00Z', 20, 110)]:
        sale = client.post(
            '/api/v1/sales',
            json={
                'document_date': date,
                'customer_id': customer_id,
                'party_name': 'Report Buyer',
                'vehicle_no': 'TRK-1',
                'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': qty, 'rate': rate, 'amount': qty * rate}],
            },
            headers=headers,
        )
        assert sale.status_code == 201

    flat = client.get('/api/v1/reports/sales', params={'group_by': 'none'}, headers=headers)
    assert flat.status_code == 200
    flat_data = flat.json()['data']
    assert len(flat_data['rows']) == 3
    assert float(flat_data['total_quantity']) == 35.0

    monthly = client.get('/api/v1/reports/sales', params={'group_by': 'month'}, headers=headers)
    assert monthly.status_code == 200
    groups = monthly.json()['data']['groups']
    by_key = {g['group_key']: g for g in groups}
    assert by_key['2026-01']['document_count'] == 2
    assert float(by_key['2026-01']['total_quantity']) == 15.0
    assert by_key['2026-02']['document_count'] == 1

    vehicle_grouped = client.get('/api/v1/reports/sales', params={'group_by': 'vehicle'}, headers=headers)
    groups_by_vehicle = vehicle_grouped.json()['data']['groups']
    assert len(groups_by_vehicle) == 1
    assert groups_by_vehicle[0]['group_key'] == 'TRK-1'
    assert groups_by_vehicle[0]['document_count'] == 3


def test_purchase_register_filters_by_supplier(client, seeded_user) -> None:
    headers = _auth_headers(client)
    _, supplier_id = _seed_accounts(client, headers)

    purchase = client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-01-10T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Report Vendor',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 50, 'rate': 80, 'amount': 4000}],
        },
        headers=headers,
    )
    assert purchase.status_code == 201

    matched = client.get('/api/v1/reports/purchases', params={'supplier_id': supplier_id}, headers=headers)
    assert matched.status_code == 200
    assert len(matched.json()['data']['rows']) == 1

    other_id = '00000000-0000-0000-0000-000000000000'
    unmatched = client.get('/api/v1/reports/purchases', params={'supplier_id': other_id}, headers=headers)
    assert unmatched.json()['data']['rows'] == []


def test_transaction_report_spans_multiple_document_types(client, seeded_user) -> None:
    headers = _auth_headers(client)
    customer_id, supplier_id = _seed_accounts(client, headers)
    _seed_stock(client, headers)

    client.post(
        '/api/v1/sales',
        json={
            'document_date': '2026-01-15T00:00:00Z',
            'customer_id': customer_id,
            'party_name': 'Report Buyer',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 5, 'rate': 100, 'amount': 500}],
        },
        headers=headers,
    )
    client.post(
        '/api/v1/purchases',
        json={
            'document_date': '2026-01-16T00:00:00Z',
            'supplier_id': supplier_id,
            'party_name': 'Report Vendor',
            'lines': [{'line_no': 1, 'legacy_item_name': '6mm Round', 'quantity_kg': 20, 'rate': 80, 'amount': 1600}],
        },
        headers=headers,
    )

    all_rows = client.get('/api/v1/reports/transactions', headers=headers)
    assert all_rows.status_code == 200
    types = {row['document_type'] for row in all_rows.json()['data']}
    assert {'sale', 'purchase'}.issubset(types)

    sales_only = client.get('/api/v1/reports/transactions', params={'document_type': 'sale'}, headers=headers)
    assert all(row['document_type'] == 'sale' for row in sales_only.json()['data'])

    searched = client.get('/api/v1/reports/transactions', params={'search': 'Report Buyer'}, headers=headers)
    assert len(searched.json()['data']) == 1


def test_stock_report_filters(client, seeded_user) -> None:
    headers = _auth_headers(client)
    stocked_item = _create_steel_item(client, headers, code='STK-1')
    zero_item = _create_steel_item(client, headers, code='STK-2')

    adjustment = client.post(
        '/api/v1/stock/adjustment',
        json={
            'document_date': '2026-01-01T00:00:00Z',
            'reason': 'Opening stock',
            'lines': [{'steel_item_id': stocked_item, 'quantity_kg': 200, 'direction': 'in'}],
        },
        headers=headers,
    )
    assert adjustment.status_code == 201

    all_items = client.get('/api/v1/reports/stock', params={'filter': 'all'}, headers=headers)
    assert all_items.status_code == 200
    by_id = {row['steel_item_id']: row for row in all_items.json()['data']}
    assert float(by_id[stocked_item]['current_qty']) == 200.0
    assert float(by_id[zero_item]['current_qty']) == 0.0

    zero_items = client.get('/api/v1/reports/stock', params={'filter': 'zero'}, headers=headers)
    zero_ids = {row['steel_item_id'] for row in zero_items.json()['data']}
    assert zero_item in zero_ids
    assert stocked_item not in zero_ids

    negative_items = client.get('/api/v1/reports/stock', params={'filter': 'negative'}, headers=headers)
    assert all(float(row['current_qty']) < 0 for row in negative_items.json()['data'])
