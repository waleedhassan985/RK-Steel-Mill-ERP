from datetime import datetime
from typing import Literal

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.inventory_engine import InventoryEngineResponse
from app.schemas.sales_purchase_reports import GroupBy, ReportsResponse
from app.services.reports_service import reports_service

router = APIRouter(prefix='/reports', tags=['reports'])


@router.get('/sales', response_model=ReportsResponse)
def sale_register(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    customer_id: str | None = Query(default=None),
    steel_item_id: str | None = Query(default=None),
    vehicle_no: str | None = Query(default=None),
    group_by: GroupBy = Query(default='none'),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ReportsResponse:
    return ReportsResponse(
        message='Sale register loaded successfully.',
        data=reports_service.register(
            db,
            'sale',
            date_from=date_from,
            date_to=date_to,
            party_id=customer_id,
            steel_item_id=steel_item_id,
            vehicle_no=vehicle_no,
            group_by=group_by,
        ),
    )


@router.get('/purchases', response_model=ReportsResponse)
def purchase_register(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    supplier_id: str | None = Query(default=None),
    steel_item_id: str | None = Query(default=None),
    vehicle_no: str | None = Query(default=None),
    group_by: GroupBy = Query(default='none'),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ReportsResponse:
    return ReportsResponse(
        message='Purchase register loaded successfully.',
        data=reports_service.register(
            db,
            'purchase',
            date_from=date_from,
            date_to=date_to,
            party_id=supplier_id,
            steel_item_id=steel_item_id,
            vehicle_no=vehicle_no,
            group_by=group_by,
        ),
    )


@router.get('/transactions', response_model=ReportsResponse)
def transaction_report(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    steel_item_id: str | None = Query(default=None),
    document_type: str | None = Query(default=None),
    vehicle_no: str | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> ReportsResponse:
    return ReportsResponse(
        message='Transaction report loaded successfully.',
        data=reports_service.transactions(
            db,
            date_from=date_from,
            date_to=date_to,
            search=search,
            steel_item_id=steel_item_id,
            document_type=document_type,
            vehicle_no=vehicle_no,
        ),
    )


@router.get('/stock', response_model=InventoryEngineResponse)
def stock_report(
    filter: Literal['all', 'low', 'zero', 'negative'] = Query(default='all'),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Stock report loaded successfully.',
        data=reports_service.stock_report(db, filter=filter),
    )
