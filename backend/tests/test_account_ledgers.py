from __future__ import annotations


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_account_ledger_crud(client, seeded_user) -> None:
    headers = _auth_headers(client)

    create = client.post(
        '/api/v1/account-ledgers',
        json={'name': 'CRUD Test Account', 'category': 'other', 'address': '123 Test St', 'phone': '555-1234'},
        headers=headers,
    )
    assert create.status_code == 201
    ledger_id = create.json()['data']['id']

    get_response = client.get(f'/api/v1/account-ledgers/{ledger_id}', headers=headers)
    assert get_response.status_code == 200
    assert get_response.json()['data']['name'] == 'CRUD Test Account'

    update = client.put(
        f'/api/v1/account-ledgers/{ledger_id}',
        json={'address': '456 Updated Ave'},
        headers=headers,
    )
    assert update.status_code == 200
    assert update.json()['data']['address'] == '456 Updated Ave'
    assert update.json()['data']['name'] == 'CRUD Test Account'

    delete = client.delete(f'/api/v1/account-ledgers/{ledger_id}', headers=headers)
    assert delete.status_code == 200
    assert delete.json()['data']['is_active'] is False

    listed = client.get('/api/v1/account-ledgers', headers=headers)
    deactivated = next(item for item in listed.json()['data'] if item['id'] == ledger_id)
    assert deactivated['is_active'] is False


def test_account_ledger_get_missing_returns_404(client, seeded_user) -> None:
    headers = _auth_headers(client)
    response = client.get('/api/v1/account-ledgers/00000000-0000-0000-0000-000000000000', headers=headers)
    assert response.status_code == 404


def test_account_ledger_search_filters_by_name(client, seeded_user) -> None:
    headers = _auth_headers(client)
    client.post('/api/v1/account-ledgers', json={'name': 'Findable Traders'}, headers=headers)
    client.post('/api/v1/account-ledgers', json={'name': 'Other Company'}, headers=headers)

    response = client.get('/api/v1/account-ledgers', params={'search': 'Findable'}, headers=headers)
    assert response.status_code == 200
    names = [item['name'] for item in response.json()['data']]
    assert names == ['Findable Traders']
