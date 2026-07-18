from __future__ import annotations

from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class AccountLedgerBase(BaseModel):
    legacy_account_no: str | None = Field(default=None, max_length=50)
    name: str = Field(min_length=1, max_length=150)
    category: str | None = Field(default=None, max_length=50)
    address: str | None = Field(default=None, max_length=255)
    phone: str | None = Field(default=None, max_length=32)
    opening_balance: Decimal = Decimal('0')
    parent_account_id: str | None = None
    is_active: bool = True


class AccountLedgerCreate(AccountLedgerBase):
    pass


class AccountLedgerUpdate(BaseModel):
    legacy_account_no: str | None = Field(default=None, max_length=50)
    name: str | None = Field(default=None, min_length=1, max_length=150)
    category: str | None = Field(default=None, max_length=50)
    address: str | None = Field(default=None, max_length=255)
    phone: str | None = Field(default=None, max_length=32)
    opening_balance: Decimal | None = None
    parent_account_id: str | None = None
    is_active: bool | None = None


class AccountLedgerOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    legacy_account_no: str | None = None
    name: str
    category: str | None = None
    address: str | None = None
    phone: str | None = None
    opening_balance: Decimal
    parent_account_id: str | None = None
    customer_id: str | None = None
    supplier_id: str | None = None
    created_at: datetime
    updated_at: datetime
    created_by: str | None = None
    updated_by: str | None = None
    is_active: bool


class DocumentLineBase(BaseModel):
    steel_item_id: str | None = None
    legacy_item_name: str | None = Field(default=None, max_length=150)
    description: str | None = Field(default=None, max_length=255)
    quantity_kg: Decimal = Field(default=Decimal('0'), ge=0)
    rate: Decimal = Field(default=Decimal('0'), ge=0)
    amount: Decimal = Field(default=Decimal('0'), ge=0)


class DocumentLineCreate(DocumentLineBase):
    line_no: int = Field(ge=1)


class DocumentLineOut(DocumentLineCreate):
    id: str
    document_id: str
    created_at: datetime
    updated_at: datetime


class DocumentBase(BaseModel):
    document_no: str | None = Field(default=None, max_length=50)
    document_date: datetime
    customer_id: str | None = None
    supplier_id: str | None = None
    account_ledger_id: str | None = None
    party_name: str | None = Field(default=None, max_length=150)
    reference_no: str | None = Field(default=None, max_length=100)
    vehicle_no: str | None = Field(default=None, max_length=50)
    driver_name: str | None = Field(default=None, max_length=100)
    description: str | None = Field(default=None, max_length=255)
    notes: str | None = Field(default=None, max_length=255)
    payment_method: Literal['cash', 'bank'] | None = None


class DocumentCreate(DocumentBase):
    lines: list[DocumentLineCreate] = Field(default_factory=list)
    allow_overpayment: bool = False


class DocumentUpdate(BaseModel):
    document_no: str | None = Field(default=None, max_length=50)
    document_date: datetime | None = None
    customer_id: str | None = None
    supplier_id: str | None = None
    account_ledger_id: str | None = None
    party_name: str | None = Field(default=None, max_length=150)
    reference_no: str | None = Field(default=None, max_length=100)
    vehicle_no: str | None = Field(default=None, max_length=50)
    driver_name: str | None = Field(default=None, max_length=100)
    description: str | None = Field(default=None, max_length=255)
    notes: str | None = Field(default=None, max_length=255)
    lines: list[DocumentLineCreate] | None = None
    status: str | None = Field(default=None, pattern='^(draft|posted|cancelled)$')


class DocumentOut(DocumentBase):
    model_config = ConfigDict(from_attributes=True)

    id: str
    document_type: str
    status: str
    total_quantity: Decimal
    total_amount: Decimal
    created_at: datetime
    updated_at: datetime
    created_by: str | None = None
    updated_by: str | None = None
    is_active: bool
    lines: list[DocumentLineOut]


class DocumentListData(BaseModel):
    items: list[DocumentOut]
    total: int
    page: int = 1
    size: int = 20
    total_pages: int = 1


class StockMovementOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    document_no: str
    document_type: str
    transaction_type: str
    transaction_date: datetime
    steel_item_id: str | None = None
    legacy_item_name: str | None = None
    party_name: str | None = None
    quantity_kg: Decimal
    direction: str
    vehicle_no: str | None = None
    description: str | None = None
    created_at: datetime
    updated_at: datetime


class LedgerEntryOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    document_id: str | None = None
    account_ledger_id: str | None = None
    ledger_name: str
    entry_type: str
    amount: Decimal
    narration: str | None = None
    created_at: datetime
    updated_at: datetime


class StockSummaryOut(BaseModel):
    current_stock: float


class StockAdjustmentLine(BaseModel):
    steel_item_id: str | None = None
    legacy_item_name: str | None = Field(default=None, max_length=150)
    quantity_kg: Decimal = Field(gt=0)
    direction: Literal['in', 'out'] = 'in'


class StockAdjustmentCreate(BaseModel):
    document_date: datetime
    reason: str = Field(min_length=1, max_length=255)
    user_name: str | None = Field(default=None, max_length=150)
    lines: list[StockAdjustmentLine] = Field(min_length=1)


class DocumentResponse(BaseModel):
    success: bool = True
    message: str
    data: DocumentOut | DocumentListData | StockMovementOut | LedgerEntryOut | AccountLedgerOut | StockSummaryOut | list[AccountLedgerOut] | list[StockMovementOut] | None = None