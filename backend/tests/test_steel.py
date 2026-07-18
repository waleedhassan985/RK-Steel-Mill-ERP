from __future__ import annotations

from collections.abc import Callable


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_crud_search_pagination_sort_and_soft_delete(client, seeded_user) -> None:
    headers = _auth_headers(client)

    create_payloads = [
        {'code': 'ST-001', 'name': '6mm Round', 'category': 'Round', 'unit': 'KG', 'description': 'Test steel A', 'legacy_sr_no': 1},
        {'code': 'ST-002', 'name': '8mm Round', 'category': 'Round', 'unit': 'KG', 'description': 'Test steel B', 'legacy_sr_no': 2},
        {'code': 'ST-003', 'name': 'Binding Wire', 'category': 'Wire', 'unit': 'KG', 'description': 'Test steel C', 'legacy_sr_no': 3},
    ]

    created_ids: list[str] = []
    for payload in create_payloads:
        response = client.post('/api/v1/steel', json=payload, headers=headers)
        assert response.status_code == 201
        body = response.json()
        assert body['success'] is True
        created_ids.append(body['data']['id'])

    list_response = client.get('/api/v1/steel?page=1&size=2&sort_by=name&sort_order=asc', headers=headers)
    assert list_response.status_code == 200
    list_body = list_response.json()['data']
    assert list_body['pagination']['total'] == 3
    assert list_body['pagination']['total_pages'] == 2
    assert [item['name'] for item in list_body['items']] == ['6mm Round', '8mm Round']

    search_response = client.get('/api/v1/steel?search=wire', headers=headers)
    assert search_response.status_code == 200
    search_items = search_response.json()['data']['items']
    assert len(search_items) == 1
    assert search_items[0]['name'] == 'Binding Wire'

    filter_response = client.get('/api/v1/steel?category=Round&status=active', headers=headers)
    assert filter_response.status_code == 200
    assert len(filter_response.json()['data']['items']) == 2

    detail_response = client.get(f'/api/v1/steel/{created_ids[0]}', headers=headers)
    assert detail_response.status_code == 200
    assert detail_response.json()['data']['code'] == 'ST-001'

    update_response = client.put(
        f'/api/v1/steel/{created_ids[0]}',
        json={'name': '6mm Round Updated', 'unit': 'TON'},
        headers=headers,
    )
    assert update_response.status_code == 200
    assert update_response.json()['data']['name'] == '6mm Round Updated'
    assert update_response.json()['data']['unit'] == 'TON'

    delete_response = client.delete(f'/api/v1/steel/{created_ids[0]}', headers=headers)
    assert delete_response.status_code == 200
    assert delete_response.json()['data']['is_active'] is False

    inactive_response = client.get('/api/v1/steel?status=inactive', headers=headers)
    inactive_items = inactive_response.json()['data']['items']
    assert len(inactive_items) == 1
    assert inactive_items[0]['id'] == created_ids[0]


def test_rejects_duplicate_steel_code_or_name(client, seeded_user) -> None:
    headers = _auth_headers(client)

    first_response = client.post(
        '/api/v1/steel',
        json={'code': 'ST-010', 'name': '10mm Round', 'category': 'Round', 'unit': 'KG'},
        headers=headers,
    )
    assert first_response.status_code == 201

    duplicate_code_response = client.post(
        '/api/v1/steel',
        json={'code': 'ST-010', 'name': '12mm Round', 'category': 'Round', 'unit': 'KG'},
        headers=headers,
    )
    assert duplicate_code_response.status_code == 409
    assert 'unique' in duplicate_code_response.json()['detail'].lower()

    duplicate_name_response = client.post(
        '/api/v1/steel',
        json={'code': 'ST-011', 'name': '10mm Round', 'category': 'Round', 'unit': 'KG'},
        headers=headers,
    )
    assert duplicate_name_response.status_code == 409
