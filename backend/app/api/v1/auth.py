from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_session, get_current_user
from app.models.auth import User
from app.schemas.auth import AuthResponse, LoginRequest, RefreshRequest
from app.services.auth_service import authenticate_user, create_session_bundle, refresh_session_bundle, revoke_session, user_to_out

router = APIRouter(prefix='/auth', tags=['authentication'])


@router.post('/login', response_model=AuthResponse)
def login(payload: LoginRequest, db: Session = Depends(get_db)) -> AuthResponse:
    user = authenticate_user(db, payload.username, payload.password)
    token_bundle = create_session_bundle(db, user)
    return AuthResponse(message='Login successful.', data=token_bundle)


@router.post('/logout', response_model=AuthResponse)
def logout(session=Depends(get_current_session), db: Session = Depends(get_db)) -> AuthResponse:
    revoke_session(db, session)
    return AuthResponse(message='Logout successful.', data=None)


@router.post('/refresh', response_model=AuthResponse)
def refresh(payload: RefreshRequest, db: Session = Depends(get_db)) -> AuthResponse:
    token_bundle = refresh_session_bundle(db, payload.refresh_token)
    return AuthResponse(message='Token refreshed successfully.', data=token_bundle)


@router.get('/me', response_model=AuthResponse)
def me(current_user: User = Depends(get_current_user)) -> AuthResponse:
    return AuthResponse(message='Current user loaded successfully.', data=user_to_out(current_user))