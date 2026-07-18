from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, Field


class PermissionOut(BaseModel):
    code: str
    name: str


class RoleOut(BaseModel):
    code: str
    name: str
    permissions: list[PermissionOut] = Field(default_factory=list)


class UserOut(BaseModel):
    id: str
    username: str
    full_name: str | None = None
    is_active: bool
    roles: list[RoleOut] = Field(default_factory=list)


class LoginRequest(BaseModel):
    username: str = Field(min_length=1)
    password: str = Field(min_length=1)


class RefreshRequest(BaseModel):
    refresh_token: str = Field(min_length=1)


class AuthTokenBundle(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = 'bearer'
    expires_in: int
    session_id: str
    expires_at: datetime
    user: UserOut


class AuthResponse(BaseModel):
    success: bool = True
    message: str
    data: AuthTokenBundle | UserOut | None