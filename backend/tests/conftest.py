from __future__ import annotations

import os
import sys
from collections.abc import Generator

from pathlib import Path

os.environ.setdefault('JWT_SECRET_KEY', 'test-secret')

ROOT_DIR = Path(__file__).resolve().parents[1]
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import Session, sessionmaker
from sqlalchemy.pool import StaticPool

from app.api.deps import get_db
from app.db.session import Base
from app.main import create_app
from app.core.security import hash_password
from app.models.auth import Permission, Role, User


@pytest.fixture()
def engine():
    test_engine = create_engine(
        'sqlite+pysqlite:///:memory:',
        connect_args={'check_same_thread': False},
        poolclass=StaticPool,
        future=True,
    )
    Base.metadata.create_all(bind=test_engine)
    return test_engine


@pytest.fixture()
def db_session(engine) -> Generator[Session, None, None]:
    TestingSessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False, expire_on_commit=False)
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()


@pytest.fixture()
def client(db_session) -> Generator[TestClient, None, None]:
    app = create_app(init_db=False)

    def override_get_db():
        yield db_session

    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client


@pytest.fixture()
def seeded_user(db_session) -> User:
    permission = Permission(code='auth:login', name='Login', is_active=True)
    role = Role(code='admin', name='Administrator', is_active=True, permissions=[permission])
    user = User(username='admin', full_name='Admin User', password_hash=hash_password('admin123'), is_active=True, roles=[role])
    db_session.add_all([permission, role, user])
    db_session.commit()
    db_session.refresh(user)
    return user