from __future__ import annotations

from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from hashlib import sha256
from uuid import uuid4

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from passlib.context import CryptContext
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.config import get_settings
from app.models.auth import Session as AuthSession
from app.models.auth import User


pwd_context = CryptContext(schemes=['pbkdf2_sha256'], deprecated='auto')
bearer_scheme = HTTPBearer(auto_error=False)


def _as_utc(dt: datetime | None) -> datetime | None:
    if dt is None:
        return None
    if dt.tzinfo is None:
        return dt.replace(tzinfo=UTC)
    return dt.astimezone(UTC)


@dataclass(frozen=True)
class TokenData:
    user_id: str
    session_id: str
    token_type: str
    jti: str
    expires_at: datetime


def hash_password(password: str) -> str:
    return pwd_context.hash(password)


def verify_password(password: str, password_hash: str) -> bool:
    return pwd_context.verify(password, password_hash)


def hash_token(token: str) -> str:
    return sha256(token.encode('utf-8')).hexdigest()


def create_token(*, user_id: str, session_id: str, token_type: str, expires_delta: timedelta) -> tuple[str, str]:
    settings = get_settings()
    now = datetime.now(tz=UTC)
    expires_at = now + expires_delta
    jti = uuid4().hex
    payload = {
        'sub': user_id,
        'sid': session_id,
        'type': token_type,
        'jti': jti,
        'iat': int(now.timestamp()),
        'exp': int(expires_at.timestamp()),
    }
    token = jwt.encode(payload, settings.jwt_secret_key, algorithm=settings.jwt_algorithm)
    return token, jti


def decode_token(token: str) -> TokenData:
    settings = get_settings()
    try:
        payload = jwt.decode(token, settings.jwt_secret_key, algorithms=[settings.jwt_algorithm])
    except jwt.PyJWTError as exc:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Invalid or expired token.') from exc

    return TokenData(
        user_id=str(payload.get('sub')),
        session_id=str(payload.get('sid')),
        token_type=str(payload.get('type')),
        jti=str(payload.get('jti')),
        expires_at=datetime.fromtimestamp(int(payload.get('exp')), tz=UTC),
    )


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    if credentials is None or credentials.scheme.lower() != 'bearer':
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Authentication required.')

    token_data = decode_token(credentials.credentials)
    if token_data.token_type != 'access':
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Access token required.')

    user = db.get(User, token_data.user_id)
    if user is None or not user.is_active:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='User is inactive or missing.')

    session = db.get(AuthSession, token_data.session_id)
    now = datetime.now(tz=UTC)
    session_expires_at = _as_utc(session.expires_at) if session is not None else None
    session_revoked_at = _as_utc(session.revoked_at) if session is not None else None
    if session is None or session.user_id != user.id or session_revoked_at is not None or session_expires_at is None or session_expires_at <= now:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Session is inactive or expired.')

    session.last_used_at = now
    db.add(session)
    db.commit()
    db.refresh(user)
    return user


def get_current_session(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> AuthSession:
    if credentials is None or credentials.scheme.lower() != 'bearer':
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Authentication required.')
    token_data = decode_token(credentials.credentials)
    session = db.get(AuthSession, token_data.session_id)
    if session is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail='Session not found.')
    return session