from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.customer import CustomerCreate, CustomerResponse, CustomerUpdate
from app.services.customer_service import customer_service

router = APIRouter(prefix='/customers', tags=['customers'])


@router.get('', response_model=CustomerResponse)
def list_customers(
    search: str | None = Query(default=None, max_length=100),
    status: str = Query(default='all', pattern='^(all|active|inactive)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=10, ge=1, le=100),
    sort_by: str = Query(default='name'),
    sort_order: str = Query(default='asc', pattern='^(asc|desc)$'),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> CustomerResponse:
    data = customer_service.list_customer(
        db,
        search=search,
        status=status,
        page=page,
        size=size,
        sort_by=sort_by,
        sort_order=sort_order,
    )
    return CustomerResponse(message='Customers loaded successfully.', data=data)


@router.get('/{item_id}', response_model=CustomerResponse)
def get_customer(
    item_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> CustomerResponse:
    item = customer_service.get_customer(db, item_id)
    return CustomerResponse(message='Customer loaded successfully.', data=item)


@router.post('', response_model=CustomerResponse, status_code=201)
def create_customer(
    payload: CustomerCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> CustomerResponse:
    item = customer_service.create_customer(db, payload, actor_id=current_user.id)
    return CustomerResponse(message='Customer created successfully.', data=item)


@router.put('/{item_id}', response_model=CustomerResponse)
def update_customer(
    item_id: str,
    payload: CustomerUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> CustomerResponse:
    item = customer_service.update_customer(db, item_id, payload, actor_id=current_user.id)
    return CustomerResponse(message='Customer updated successfully.', data=item)


@router.delete('/{item_id}', response_model=CustomerResponse)
def delete_customer(
    item_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> CustomerResponse:
    item = customer_service.delete_customer(db, item_id, actor_id=current_user.id)
    return CustomerResponse(message='Customer deactivated successfully.', data=item)