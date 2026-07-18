from __future__ import annotations

from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel

GroupBy = Literal['none', 'day', 'month', 'party', 'item', 'vehicle']


class RegisterRow(BaseModel):
    document_id: str
    document_no: str
    date: datetime
    party_name: str | None
    item_name: str | None
    quantity_kg: Decimal
    rate: Decimal
    amount: Decimal
    vehicle_no: str | None
    driver_name: str | None


class RegisterGroupRow(BaseModel):
    group_key: str
    document_count: int
    total_quantity: Decimal
    total_amount: Decimal
    average_rate: Decimal


class RegisterReportOut(BaseModel):
    group_by: GroupBy
    total_quantity: Decimal
    total_amount: Decimal
    rows: list[RegisterRow] | None = None
    groups: list[RegisterGroupRow] | None = None


class TransactionReportRow(BaseModel):
    document_id: str
    document_type: str
    document_no: str
    date: datetime
    party_name: str | None
    vehicle_no: str | None
    item_name: str | None
    quantity_kg: Decimal
    amount: Decimal
    status: str


class ReportsResponse(BaseModel):
    success: bool = True
    message: str
    data: RegisterReportOut | list[TransactionReportRow] | None = None
