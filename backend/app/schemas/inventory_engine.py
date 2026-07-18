from __future__ import annotations

from datetime import date, datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class CurrentStockItemOut(BaseModel):
    steel_item_id: str
    item_code: str
    item_name: str
    current_qty: Decimal
    unit: str | None = None
    reorder_level: Decimal
    status: Literal['HEALTHY', 'LOW', 'CRITICAL']


class StockAgingItemOut(BaseModel):
    steel_item_id: str
    item_code: str
    item_name: str
    current_qty: Decimal
    last_movement_date: datetime | None = None
    days_since_movement: int | None = None
    aging_category: Literal['FRESH', 'ACTIVE', 'AGED', 'STALE', 'NO_MOVEMENT']


class MovementAnalysisOut(BaseModel):
    steel_item_id: str | None = None
    period_days: int
    total_inward: Decimal
    total_outward: Decimal
    average_daily_outflow: Decimal
    movement_variance: Decimal
    trend: Literal['INCREASING', 'STABLE', 'DECREASING']


class MovementDailyPointOut(BaseModel):
    movement_date: date
    inward: Decimal
    outward: Decimal


class VelocityRankingItemOut(BaseModel):
    steel_item_id: str
    item_code: str
    item_name: str
    total_inward: Decimal
    total_outward: Decimal


class PhysicalCountLine(BaseModel):
    steel_item_id: str
    physical_qty: Decimal = Field(ge=0)
    reason_variance: str | None = Field(default=None, max_length=255)


class PhysicalCountCreate(BaseModel):
    count_date: datetime
    items: list[PhysicalCountLine] = Field(min_length=1)


class PhysicalCountLineResult(BaseModel):
    steel_item_id: str
    system_qty: Decimal
    physical_qty: Decimal
    variance: Decimal


class PhysicalCountResult(BaseModel):
    document_id: str | None = None
    document_no: str | None = None
    lines: list[PhysicalCountLineResult]


class StockLedgerOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    steel_item_id: str | None
    ledger_date: date
    opening_balance: Decimal
    inward_qty: Decimal
    outward_qty: Decimal
    closing_balance: Decimal
    created_at: datetime


class InventoryEngineResponse(BaseModel):
    success: bool = True
    message: str
    data: (
        list[CurrentStockItemOut]
        | list[StockAgingItemOut]
        | list[MovementDailyPointOut]
        | list[VelocityRankingItemOut]
        | MovementAnalysisOut
        | PhysicalCountResult
        | StockLedgerOut
        | list[StockLedgerOut]
        | None
    ) = None
