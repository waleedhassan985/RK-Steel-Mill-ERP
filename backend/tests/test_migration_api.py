from __future__ import annotations

from datetime import datetime

import openpyxl


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def _build_minimal_workbook(tmp_path):
    wb = openpyxl.Workbook()
    wb.remove(wb.active)

    steel = wb.create_sheet('STEEL MANAGMENT')
    steel.append(['SR.NO', 'Name', 'STEEL'])
    steel.append([1, 'R.K Steel', '6mm Round'])

    ledger = wb.create_sheet('ACC LEDGER')
    ledger.append(['ACC NO#', 'DATE', 'ACCOUNT TITLE', 'ADDRESS'])
    ledger.append(['ACC-1', datetime(2024, 1, 1), 'API TEST TRADERS', 'Test Address'])

    sp = wb.create_sheet('SALE PURCHASE')
    sp.append(['SrNO', 'DATE', 'VEHICLE', 'NAME', 'SIZE', 'TRN TYPE', 'WEIGHT'])
    sp.append([1, datetime(2024, 1, 1), None, 'opening stock', '6mm Round', 'PURCHASE', 500])
    sp.append([2, datetime(2024, 1, 2), 'TRK-1', 'Ali Traders', '6mm Round', 'SALE', 100])

    stock = wb.create_sheet('STOCK')
    stock.append(['Name', 'STEEL', 'PURCHASE', 'SALE', 'B.W PURCHASE', 'B.W SALE', 'WT.W PURCHASE', 'Wt.W SALE', 'RECON - IN', 'RECON - OUT', 'TOTAL STOCK'])
    stock.append(['R.K Steel', '6mm Round', 500, 100, 0, 0, 0, 0, 0, 0, 400])

    path = tmp_path / 'api_test_workbook.xlsx'
    wb.save(path)
    return str(path)


def test_migration_dry_run_via_api(client, seeded_user, tmp_path) -> None:
    headers = _auth_headers(client)
    file_path = _build_minimal_workbook(tmp_path)

    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': file_path, 'commit': False},
        headers=headers,
    )
    assert response.status_code == 200
    body = response.json()
    assert 'dry-run' in body['message'].lower()
    data = body['data']
    assert data['mode'] == 'dry_run'
    assert data['movement_rows_read'] == 2
    assert data['reconciliation_ok'] is True

    # Dry run must make zero writes.
    listed = client.get('/api/v1/steel', headers=headers)
    assert listed.json()['data']['pagination']['total'] == 0


def test_migration_commit_via_api(client, seeded_user, tmp_path) -> None:
    headers = _auth_headers(client)
    file_path = _build_minimal_workbook(tmp_path)

    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': file_path, 'commit': True},
        headers=headers,
    )
    assert response.status_code == 200
    body = response.json()
    assert 'committed' in body['message'].lower()
    assert body['data']['movement_rows_imported'] == 2

    listed = client.get('/api/v1/steel', headers=headers)
    assert listed.json()['data']['pagination']['total'] == 1

    stock = client.get('/api/v1/stock', headers=headers)
    assert float(stock.json()['data']['current_stock']) == 400.0


def test_migration_missing_file_returns_404(client, seeded_user) -> None:
    headers = _auth_headers(client)
    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': '/nonexistent/workbook.xlsx', 'commit': False},
        headers=headers,
    )
    assert response.status_code == 404


def test_migration_missing_worksheet_returns_400(client, seeded_user, tmp_path) -> None:
    headers = _auth_headers(client)
    wb = openpyxl.Workbook()
    path = tmp_path / 'incomplete.xlsx'
    wb.save(path)

    response = client.post(
        '/api/v1/migration/legacy-import',
        json={'file_path': str(path), 'commit': False},
        headers=headers,
    )
    assert response.status_code == 400
    assert 'worksheet' in response.json()['detail'].lower()


def test_migration_requires_authentication(client, tmp_path) -> None:
    file_path = _build_minimal_workbook(tmp_path)
    response = client.post('/api/v1/migration/legacy-import', json={'file_path': file_path, 'commit': False})
    assert response.status_code == 401
