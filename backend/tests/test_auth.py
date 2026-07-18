from __future__ import annotations


def test_login_me_refresh_logout_flow(client, seeded_user):
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    payload = response.json()
    assert payload['success'] is True
    assert payload['data']['access_token']
    assert payload['data']['refresh_token']
    assert payload['data']['user']['username'] == 'admin'
    access_token = payload['data']['access_token']
    refresh_token = payload['data']['refresh_token']

    me_response = client.get('/api/v1/auth/me', headers={'Authorization': f'Bearer {access_token}'})
    assert me_response.status_code == 200
    me_payload = me_response.json()
    assert me_payload['data']['username'] == 'admin'
    assert me_payload['data']['roles'][0]['code'] == 'admin'

    refresh_response = client.post('/api/v1/auth/refresh', json={'refresh_token': refresh_token})
    assert refresh_response.status_code == 200
    refresh_payload = refresh_response.json()
    assert refresh_payload['data']['access_token'] != access_token

    logout_response = client.post('/api/v1/auth/logout', headers={'Authorization': f'Bearer {access_token}'})
    assert logout_response.status_code == 200

    me_after_logout = client.get('/api/v1/auth/me', headers={'Authorization': f'Bearer {access_token}'})
    assert me_after_logout.status_code == 401


def test_login_rejects_invalid_credentials(client, seeded_user):
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'wrong'})
    assert response.status_code == 401
    assert response.json()['detail'] == 'Invalid username or password.'