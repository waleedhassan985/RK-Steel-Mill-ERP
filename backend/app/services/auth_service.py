from __future__ import annotations

from datetime import UTC, datetime, timedelta

from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.core.config import get_settings
from app.core.security import create_token, hash_password, hash_token, verify_password
from app.models.auth import Permission, Role, Session as AuthSession, User
from app.schemas.auth import AuthTokenBundle, PermissionOut, RoleOut, UserOut


def _as_utc(dt: datetime | None) -> datetime | None:
    if dt is None:
        return None
    if dt.tzinfo is None:
        return dt.replace(tzinfo=UTC)
    return dt.astimezone(UTC)


def user_to_out(user: User) -> UserOut:
    roles = []
    for role in user.roles:
        permissions = [PermissionOut(code=permission.code, name=permission.name) for permission in role.permissions]
        roles.append(RoleOut(code=role.code, name=role.name, permissions=permissions))
    return UserOut(id=user.id, username=user.username, full_name=user.full_name, is_active=user.is_active, roles=roles)


def _find_user_by_username(db: Session, username: str) -> User | None:
    stmt = select(User).where(User.username == username, User.is_active.is_(True)).options(
        selectinload(User.roles).selectinload(Role.permissions)
    )
    return db.scalars(stmt).first()


def seed_initial_auth_data(db: Session) -> None:
    settings = get_settings()
    if db.query(User).count() > 0:
        return

    permissions = []
    for code, name in [
        ('auth:login', 'Login'),
        ('auth:sessions:manage', 'Manage sessions'),
        ('auth:roles:manage', 'Manage roles'),
        ('auth:permissions:manage', 'Manage permissions'),
        ('auth:users:manage', 'Manage users'),
    ]:
        permission = Permission(code=code, name=name, is_active=True)
        db.add(permission)
        permissions.append(permission)

    role = Role(code='admin', name='Administrator', description='Bootstrap administrator role', is_active=True)
    role.permissions = permissions
    db.add(role)

    user = User(
        username=settings.bootstrap_admin_username,
        full_name='System Administrator',
        password_hash=hash_password(settings.bootstrap_admin_password),
        is_active=True,
        roles=[role],
    )
    db.add(user)
    db.commit()


def authenticate_user(db: Session, username: str, password: str) -> User:
    user = _find_user_by_username(db, username)
    if user is None or not verify_password(password, user.password_hash):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Invalid username or password.')
    return user


def create_session_bundle(db: Session, user: User) -> AuthTokenBundle:
    settings = get_settings()
    now = datetime.now(tz=UTC)
    refresh_expires_at = now + timedelta(days=settings.refresh_token_expire_days)

    session = AuthSession(
        user_id=user.id,
        refresh_token_hash='',
        access_token_jti='',
        expires_at=refresh_expires_at,
        last_used_at=now,
    )
    db.add(session)
    db.flush()

    access_token, access_jti = create_token(
        user_id=user.id,
        session_id=session.id,
        token_type='access',
        expires_delta=timedelta(minutes=settings.access_token_expire_minutes),
    )
    refresh_token, _ = create_token(
        user_id=user.id,
        session_id=session.id,
        token_type='refresh',
        expires_delta=timedelta(days=settings.refresh_token_expire_days),
    )

    session.access_token_jti = access_jti
    session.refresh_token_hash = hash_token(refresh_token)
    db.add(session)

    user.last_login_at = now
    db.add(user)
    db.commit()
    db.refresh(session)
    db.refresh(user)

    return AuthTokenBundle(
        access_token=access_token,
        refresh_token=refresh_token,
        expires_in=settings.access_token_expire_minutes * 60,
        session_id=session.id,
        expires_at=session.expires_at,
        user=user_to_out(user),
    )


def refresh_session_bundle(db: Session, refresh_token: str) -> AuthTokenBundle:
    from app.core.security import decode_token

    settings = get_settings()
    token_data = decode_token(refresh_token)
    if token_data.token_type != 'refresh':
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Refresh token required.')

    session = db.get(AuthSession, token_data.session_id)
    now = datetime.now(tz=UTC)
    session_expires_at = _as_utc(session.expires_at) if session is not None else None
    session_revoked_at = _as_utc(session.revoked_at) if session is not None else None
    if session is None or session_revoked_at is not None or session_expires_at is None or session_expires_at <= now:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Session is inactive or expired.')
    if session.refresh_token_hash != hash_token(refresh_token):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Refresh token mismatch.')

    user = db.get(User, session.user_id)
    if user is None or not user.is_active:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='User is inactive or missing.')

    access_token, access_jti = create_token(
        user_id=user.id,
        session_id=session.id,
        token_type='access',
        expires_delta=timedelta(minutes=settings.access_token_expire_minutes),
    )
    new_refresh_token, _ = create_token(
        user_id=user.id,
        session_id=session.id,
        token_type='refresh',
        expires_delta=timedelta(days=settings.refresh_token_expire_days),
    )

    session.refresh_token_hash = hash_token(new_refresh_token)
    session.access_token_jti = access_jti
    session.last_used_at = now
    db.add(session)
    db.commit()
    db.refresh(user)
    db.refresh(session)

    return AuthTokenBundle(
        access_token=access_token,
        refresh_token=new_refresh_token,
        expires_in=settings.access_token_expire_minutes * 60,
        session_id=session.id,
        expires_at=session.expires_at,
        user=user_to_out(user),
    )


def revoke_session(db: Session, session: AuthSession) -> None:
    session.revoked_at = datetime.now(tz=UTC)
    session.last_used_at = datetime.now(tz=UTC)
    db.add(session)
    db.commit()