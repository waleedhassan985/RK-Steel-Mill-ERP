from datetime import date

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.accounting import DocumentResponse, StockAdjustmentCreate, StockMovementOut, StockSummaryOut
from app.schemas.inventory_engine import InventoryEngineResponse, PhysicalCountCreate
from app.services.accounting_service import accounting_service
from app.services.inventory_service import inventory_service

router = APIRouter(prefix='/stock', tags=['inventory'])
engine_router = APIRouter(prefix='/inventory', tags=['inventory-engine'])


@router.get('', response_model=DocumentResponse)
def current_stock(
    steel_item_id: str | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    return DocumentResponse(
        message='Current stock loaded successfully.',
        data=StockSummaryOut(current_stock=accounting_service.current_stock(db, steel_item_id=steel_item_id)),
    )


@router.get('/history', response_model=DocumentResponse)
def stock_history(
    steel_item_id: str | None = Query(default=None),
    document_type: str | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    return DocumentResponse(
        message='Stock history loaded successfully.',
        data=[StockMovementOut.model_validate(item) for item in accounting_service.stock_history(db, steel_item_id=steel_item_id, document_type=document_type)],
    )


@router.get('/adjustments', response_model=DocumentResponse)
def stock_adjustment_history(
    steel_item_id: str | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    return DocumentResponse(
        message='Stock adjustment history loaded successfully.',
        data=[StockMovementOut.model_validate(item) for item in accounting_service.stock_history(db, steel_item_id=steel_item_id, document_type='adjustment')],
    )


@router.post('/adjustment', response_model=DocumentResponse, status_code=201)
def stock_adjustment(
    payload: StockAdjustmentCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    return DocumentResponse(
        message='Stock adjustment created successfully.',
        data=accounting_service.create_stock_adjustment(db, payload, actor_id=current_user.id),
    )


@engine_router.get('/current-stock', response_model=InventoryEngineResponse)
def current_stock_by_item(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Current stock loaded successfully.',
        data=inventory_service.current_stock(db),
    )


@engine_router.get('/stock-aging', response_model=InventoryEngineResponse)
def stock_aging(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Stock aging loaded successfully.',
        data=inventory_service.stock_aging(db),
    )


@engine_router.get('/movement-analysis', response_model=InventoryEngineResponse)
def movement_analysis(
    steel_item_id: str | None = Query(default=None),
    days: int = Query(default=30, ge=1, le=365),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Movement analysis loaded successfully.',
        data=inventory_service.movement_analysis(db, steel_item_id=steel_item_id, days=days),
    )


@engine_router.get('/movement-series', response_model=InventoryEngineResponse)
def movement_series(
    steel_item_id: str | None = Query(default=None),
    days: int = Query(default=30, ge=1, le=365),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Movement series loaded successfully.',
        data=inventory_service.movement_series(db, steel_item_id=steel_item_id, days=days),
    )


@engine_router.get('/velocity-ranking', response_model=InventoryEngineResponse)
def velocity_ranking(
    days: int = Query(default=30, ge=1, le=365),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Velocity ranking loaded successfully.',
        data=inventory_service.velocity_ranking(db, days=days),
    )


@engine_router.post('/physical-count', response_model=InventoryEngineResponse, status_code=201)
def physical_count(
    payload: PhysicalCountCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Physical count reconciled successfully.',
        data=inventory_service.physical_count(db, payload, actor_id=current_user.id),
    )


@engine_router.post('/ledger-snapshot', response_model=InventoryEngineResponse, status_code=201)
def generate_ledger_snapshot(
    ledger_date: date = Query(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Stock ledger snapshot generated successfully.',
        data=inventory_service.generate_ledger_snapshot(db, ledger_date),
    )


@engine_router.get('/stock-ledger', response_model=InventoryEngineResponse)
def list_stock_ledger(
    steel_item_id: str | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> InventoryEngineResponse:
    return InventoryEngineResponse(
        message='Stock ledger loaded successfully.',
        data=inventory_service.list_ledger_snapshots(db, steel_item_id=steel_item_id),
    )