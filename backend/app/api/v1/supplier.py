from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.supplier import SupplierCreate, SupplierResponse, SupplierUpdate
from app.services.supplier_service import supplier_service

router = APIRouter(prefix='/suppliers', tags=['suppliers'])


@router.get('', response_model=SupplierResponse)
def list_suppliers(
    search: str | None = Query(default=None, max_length=100),
    status: str = Query(default='all', pattern='^(all|active|inactive)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=10, ge=1, le=100),
    sort_by: str = Query(default='name'),
    sort_order: str = Query(default='asc', pattern='^(asc|desc)$'),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SupplierResponse:
    data = supplier_service.list_supplier(
        db,
        search=search,
        status=status,
        page=page,
        size=size,
        sort_by=sort_by,
        sort_order=sort_order,
    )
    return SupplierResponse(message='Suppliers loaded successfully.', data=data)


@router.get('/{item_id}', response_model=SupplierResponse)
def get_supplier(
    item_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SupplierResponse:
    item = supplier_service.get_supplier(db, item_id)
    return SupplierResponse(message='Supplier loaded successfully.', data=item)


@router.post('', response_model=SupplierResponse, status_code=201)
def create_supplier(
    payload: SupplierCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SupplierResponse:
    item = supplier_service.create_supplier(db, payload, actor_id=current_user.id)
    return SupplierResponse(message='Supplier created successfully.', data=item)


@router.put('/{item_id}', response_model=SupplierResponse)
def update_supplier(
    item_id: str,
    payload: SupplierUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SupplierResponse:
    item = supplier_service.update_supplier(db, item_id, payload, actor_id=current_user.id)
    return SupplierResponse(message='Supplier updated successfully.', data=item)


@router.delete('/{item_id}', response_model=SupplierResponse)
def delete_supplier(
    item_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SupplierResponse:
    item = supplier_service.delete_supplier(db, item_id, actor_id=current_user.id)
    return SupplierResponse(message='Supplier deactivated successfully.', data=item)