from __future__ import annotations

from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field


class SteelBase(BaseModel):
    code: str = Field(min_length=1, max_length=50)
    name: str = Field(min_length=1, max_length=150)
    category: str | None = Field(default=None, max_length=100)
    unit: str | None = Field(default=None, max_length=32)
    description: str | None = None
    legacy_sr_no: int | None = Field(default=None, ge=1)
    reorder_level: Decimal = Field(default=Decimal('0'), ge=0)
    economic_order_qty: Decimal | None = Field(default=None, ge=0)
    lead_time_days: int = Field(default=0, ge=0)
    is_active: bool = True


class SteelCreate(SteelBase):
    pass


class SteelUpdate(BaseModel):
    code: str | None = Field(default=None, min_length=1, max_length=50)
    name: str | None = Field(default=None, min_length=1, max_length=150)
    category: str | None = Field(default=None, max_length=100)
    unit: str | None = Field(default=None, max_length=32)
    description: str | None = None
    legacy_sr_no: int | None = Field(default=None, ge=1)
    reorder_level: Decimal | None = Field(default=None, ge=0)
    economic_order_qty: Decimal | None = Field(default=None, ge=0)
    lead_time_days: int | None = Field(default=None, ge=0)
    is_active: bool | None = None


class SteelOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    code: str
    name: str
    category: str | None = None
    unit: str | None = None
    description: str | None = None
    legacy_sr_no: int | None = None
    reorder_level: Decimal = Decimal('0')
    economic_order_qty: Decimal | None = None
    lead_time_days: int = 0
    created_at: datetime
    updated_at: datetime
    created_by: str | None = None
    updated_by: str | None = None
    is_active: bool


class SteelPaginationMeta(BaseModel):
    total: int
    page: int
    size: int
    total_pages: int
    sort_by: str
    sort_order: str
    search: str | None = None
    category: str | None = None
    status: str = 'all'


class SteelListData(BaseModel):
    items: list[SteelOut]
    pagination: SteelPaginationMeta


class SteelResponse(BaseModel):
    success: bool = True
    message: str
    data: SteelOut | SteelListData | None = None
