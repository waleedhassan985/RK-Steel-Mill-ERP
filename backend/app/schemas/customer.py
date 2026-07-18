from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class CustomerBase(BaseModel):
    name: str = Field(min_length=1, max_length=150)
    mobile: str = Field(min_length=1, max_length=32)
    phone: str | None = Field(default=None, max_length=32)
    address: str | None = Field(default=None, max_length=255)
    is_active: bool = True


class CustomerCreate(CustomerBase):
    pass


class CustomerUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=150)
    mobile: str | None = Field(default=None, min_length=1, max_length=32)
    phone: str | None = Field(default=None, max_length=32)
    address: str | None = Field(default=None, max_length=255)
    is_active: bool | None = None


class CustomerOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    name: str
    mobile: str
    phone: str | None = None
    address: str | None = None
    created_at: datetime
    updated_at: datetime
    created_by: str | None = None
    updated_by: str | None = None
    is_active: bool


class CustomerPaginationMeta(BaseModel):
    total: int
    page: int
    size: int
    total_pages: int
    sort_by: str
    sort_order: str
    search: str | None = None
    status: str = 'all'


class CustomerListData(BaseModel):
    items: list[CustomerOut]
    pagination: CustomerPaginationMeta


class CustomerResponse(BaseModel):
    success: bool = True
    message: str
    data: CustomerOut | CustomerListData | None = None