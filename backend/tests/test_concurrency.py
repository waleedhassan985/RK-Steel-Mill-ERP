"""Phase 10 concurrency smoke test: fires many simultaneous requests at
shared read/write endpoints and checks nothing deadlocks, crashes, or
corrupts data.

Unlike the rest of the suite, this doesn't reuse the shared `client`/
`db_session` fixtures — those override `get_db` to hand every request the
same long-lived Session object, which is fine for sequential tests but isn't
how the real app behaves and isn't thread-safe. Production's `get_db()`
(app/db/session.py) opens a fresh Session per request; this test mirrors
that with a session-per-call factory bound to the same in-memory SQLite
engine, so it's actually exercising the app's concurrency behavior rather
than the test fixture's simplification.

This still runs against SQLite (which serializes writes globally), so it
validates the application layer doesn't break under concurrent access — it
isn't a Postgres throughput benchmark.
"""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor, as_completed

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.api.deps import get_db
from app.core.security import hash_password
from app.db.session import Base
from app.main import create_app
from app.models.auth import Permission, Role, User


@pytest.fixture()
def concurrent_client(tmp_path):
    # A real file (not :memory:+StaticPool) so each thread gets its own
    # connection instead of all sessions multiplexing onto one shared
    # connection object — StaticPool isn't safe for genuinely simultaneous
    # use from multiple threads and produces spurious corruption under load.
    # SQLite still serializes writes at the file level (unlike Postgres),
    # so this exercises correctness under concurrency, not throughput.
    db_path = tmp_path / 'concurrency_test.db'
    engine = create_engine(f'sqlite+pysqlite:///{db_path}', connect_args={'timeout': 30}, future=True)
    Base.metadata.create_all(bind=engine)
    session_factory = sessionmaker(bind=engine, autoflush=False, autocommit=False, expire_on_commit=False)

    seed_db = session_factory()
    permission = Permission(code='auth:login', name='Login', is_active=True)
    role = Role(code='admin', name='Administrator', is_active=True, permissions=[permission])
    user = User(username='admin', full_name='Admin User', password_hash=hash_password('admin123'), is_active=True, roles=[role])
    seed_db.add_all([permission, role, user])
    seed_db.commit()
    seed_db.close()

    app = create_app(init_db=False)

    def override_get_db():
        # A fresh Session per call, matching production's real get_db().
        db = session_factory()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client


def _auth_headers(client) -> dict[str, str]:
    response = client.post('/api/v1/auth/login', json={'username': 'admin', 'password': 'admin123'})
    assert response.status_code == 200
    token = response.json()['data']['access_token']
    return {'Authorization': f'Bearer {token}'}


def test_concurrent_reads_do_not_error(concurrent_client) -> None:
    headers = _auth_headers(concurrent_client)
    concurrent_client.post('/api/v1/steel', json={'code': 'CONC-1', 'name': 'Concurrency Item', 'unit': 'KG'}, headers=headers)

    def _read(_: int) -> int:
        response = concurrent_client.get('/api/v1/steel', headers=headers)
        return response.status_code

    with ThreadPoolExecutor(max_workers=20) as executor:
        futures = [executor.submit(_read, i) for i in range(50)]
        statuses = [future.result() for future in as_completed(futures)]

    assert len(statuses) == 50
    assert all(status == 200 for status in statuses)


def test_concurrent_stock_adjustments_stay_consistent(concurrent_client) -> None:
    headers = _auth_headers(concurrent_client)
    steel = concurrent_client.post(
        '/api/v1/steel', json={'code': 'CONC-2', 'name': 'Concurrency Adjust Item', 'unit': 'KG'}, headers=headers
    )
    steel_id = steel.json()['data']['id']

    def _adjust(i: int) -> int:
        response = concurrent_client.post(
            '/api/v1/stock/adjustment',
            json={
                'document_date': '2026-01-01T00:00:00Z',
                'reason': f'Concurrent adjustment {i}',
                'lines': [{'steel_item_id': steel_id, 'quantity_kg': 1, 'direction': 'in'}],
            },
            headers=headers,
        )
        return response.status_code

    with ThreadPoolExecutor(max_workers=10) as executor:
        futures = [executor.submit(_adjust, i) for i in range(30)]
        statuses = [future.result() for future in as_completed(futures)]

    assert all(status == 201 for status in statuses), statuses

    stock = concurrent_client.get('/api/v1/stock', params={'steel_item_id': steel_id}, headers=headers)
    # No lost updates: every one of the 30 concurrent +1kg adjustments must
    # be reflected, even though they raced against each other.
    assert float(stock.json()['data']['current_stock']) == 30.0
