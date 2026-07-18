from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_crud_search_pagination_and_soft_delete(client, seeded_user) -> None:
    headers = _auth_headers(client)

    create_payloads = [
        {'name': 'Alpha Traders', 'mobile': '+92 300 1111111', 'phone': '042-1111111', 'address': 'City One'},
        {'name': 'Beta Industries', 'mobile': '+92 300 2222222', 'phone': '042-2222222', 'address': 'City Two'},
        {'name': 'Gamma Supplies', 'mobile': '+92 300 3333333', 'phone': '042-3333333', 'address': 'City Three'},
    ]

    created_ids: list[str] = []
    for payload in create_payloads:
        response = client.post('/api/v1/customers', json=payload, headers=headers)
        assert response.status_code == 201
        body = response.json()
        assert body['success'] is True
        created_ids.append(body['data']['id'])

    list_response = client.get('/api/v1/customers?page=1&size=2&sort_by=name&sort_order=asc', headers=headers)
    assert list_response.status_code == 200
    list_body = list_response.json()['data']
    assert list_body['pagination']['total'] == 3
    assert list_body['pagination']['total_pages'] == 2
    assert [item['name'] for item in list_body['items']] == ['Alpha Traders', 'Beta Industries']

    search_response = client.get('/api/v1/customers?search=gamma', headers=headers)
    assert search_response.status_code == 200
    search_items = search_response.json()['data']['items']
    assert len(search_items) == 1
    assert search_items[0]['name'] == 'Gamma Supplies'

    detail_response = client.get(f'/api/v1/customers/{created_ids[0]}', headers=headers)
    assert detail_response.status_code == 200
    assert detail_response.json()['data']['mobile'] == '+92 300 1111111'

    update_response = client.put(
        f'/api/v1/customers/{created_ids[0]}',
        json={'name': 'Alpha Traders Updated', 'mobile': '+92 300 9999999'},
        headers=headers,
    )
    assert update_response.status_code == 200
    assert update_response.json()['data']['name'] == 'Alpha Traders Updated'
    assert update_response.json()['data']['mobile'] == '+92 300 9999999'

    delete_response = client.delete(f'/api/v1/customers/{created_ids[0]}', headers=headers)
    assert delete_response.status_code == 200
    assert delete_response.json()['data']['is_active'] is False

    inactive_response = client.get('/api/v1/customers?status=inactive', headers=headers)
    inactive_items = inactive_response.json()['data']['items']
    assert len(inactive_items) == 1
    assert inactive_items[0]['id'] == created_ids[0]


def test_rejects_duplicate_customer_name_and_invalid_mobile(client, seeded_user) -> None:
    headers = _auth_headers(client)

    first_response = client.post(
        '/api/v1/customers',
        json={'name': 'Delta Traders', 'mobile': '+92 300 4444444', 'phone': '042-4444444'},
        headers=headers,
    )
    assert first_response.status_code == 201

    duplicate_response = client.post(
        '/api/v1/customers',
        json={'name': 'Delta Traders', 'mobile': '+92 300 5555555', 'phone': '042-5555555'},
        headers=headers,
    )
    assert duplicate_response.status_code == 409
    assert 'unique' in duplicate_response.json()['detail'].lower()

    invalid_mobile_response = client.post(
        '/api/v1/customers',
        json={'name': 'Invalid Mobile', 'mobile': 'abc123', 'phone': '042-6666666'},
        headers=headers,
    )
    assert invalid_mobile_response.status_code == 400