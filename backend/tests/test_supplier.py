from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_crud_search_pagination_and_soft_delete(client, seeded_user) -> None:
    headers = _auth_headers(client)

    create_payloads = [
        {'name': 'Noble Metals', 'mobile': '+92 310 1111111', 'phone': '041-1111111', 'address': 'Supplier City One'},
        {'name': 'Prime Supplies', 'mobile': '+92 310 2222222', 'phone': '041-2222222', 'address': 'Supplier City Two'},
        {'name': 'Union Traders', 'mobile': '+92 310 3333333', 'phone': '041-3333333', 'address': 'Supplier City Three'},
    ]

    created_ids: list[str] = []
    for payload in create_payloads:
        response = client.post('/api/v1/suppliers', json=payload, headers=headers)
        assert response.status_code == 201
        body = response.json()
        assert body['success'] is True
        created_ids.append(body['data']['id'])

    list_response = client.get('/api/v1/suppliers?page=1&size=2&sort_by=name&sort_order=asc', headers=headers)
    assert list_response.status_code == 200
    list_body = list_response.json()['data']
    assert list_body['pagination']['total'] == 3
    assert list_body['pagination']['total_pages'] == 2
    assert [item['name'] for item in list_body['items']] == ['Noble Metals', 'Prime Supplies']

    search_response = client.get('/api/v1/suppliers?search=union', headers=headers)
    assert search_response.status_code == 200
    search_items = search_response.json()['data']['items']
    assert len(search_items) == 1
    assert search_items[0]['name'] == 'Union Traders'

    detail_response = client.get(f'/api/v1/suppliers/{created_ids[0]}', headers=headers)
    assert detail_response.status_code == 200
    assert detail_response.json()['data']['mobile'] == '+92 310 1111111'

    update_response = client.put(
        f'/api/v1/suppliers/{created_ids[0]}',
        json={'name': 'Noble Metals Updated', 'mobile': '+92 310 9999999'},
        headers=headers,
    )
    assert update_response.status_code == 200
    assert update_response.json()['data']['name'] == 'Noble Metals Updated'
    assert update_response.json()['data']['mobile'] == '+92 310 9999999'

    delete_response = client.delete(f'/api/v1/suppliers/{created_ids[0]}', headers=headers)
    assert delete_response.status_code == 200
    assert delete_response.json()['data']['is_active'] is False

    inactive_response = client.get('/api/v1/suppliers?status=inactive', headers=headers)
    inactive_items = inactive_response.json()['data']['items']
    assert len(inactive_items) == 1
    assert inactive_items[0]['id'] == created_ids[0]


def test_rejects_duplicate_supplier_name_and_invalid_mobile(client, seeded_user) -> None:
    headers = _auth_headers(client)

    first_response = client.post(
        '/api/v1/suppliers',
        json={'name': 'Delta Supplies', 'mobile': '+92 310 4444444', 'phone': '041-4444444'},
        headers=headers,
    )
    assert first_response.status_code == 201

    duplicate_response = client.post(
        '/api/v1/suppliers',
        json={'name': 'Delta Supplies', 'mobile': '+92 310 5555555', 'phone': '041-5555555'},
        headers=headers,
    )
    assert duplicate_response.status_code == 409
    assert 'unique' in duplicate_response.json()['detail'].lower()

    invalid_mobile_response = client.post(
        '/api/v1/suppliers',
        json={'name': 'Invalid Mobile', 'mobile': 'abc123', 'phone': '041-6666666'},
        headers=headers,
    )
    assert invalid_mobile_response.status_code == 400