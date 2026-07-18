from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.steel import SteelCreate, SteelResponse, SteelUpdate
from app.services.steel_service import steel_service

router = APIRouter(prefix='/steel', tags=['steel management'])


@router.get('', response_model=SteelResponse)
def list_steel(
    search: str | None = Query(default=None, max_length=100),
    category: str | None = Query(default=None, max_length=100),
    status: str = Query(default='all', pattern='^(all|active|inactive)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=10, ge=1, le=100),
    sort_by: str = Query(default='name'),
    sort_order: str = Query(default='asc', pattern='^(asc|desc)$'),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SteelResponse:
    data = steel_service.list_steel(
        db,
        search=search,
        category=category,
        status=status,
        page=page,
        size=size,
        sort_by=sort_by,
        sort_order=sort_order,
    )
    return SteelResponse(message='Steel items loaded successfully.', data=data)


@router.get('/{item_id}', response_model=SteelResponse)
def get_steel(
    item_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SteelResponse:
    item = steel_service.get_steel(db, item_id)
    return SteelResponse(message='Steel item loaded successfully.', data=item)


@router.post('', response_model=SteelResponse, status_code=201)
def create_steel(
    payload: SteelCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SteelResponse:
    item = steel_service.create_steel(db, payload, actor_id=current_user.id)
    return SteelResponse(message='Steel item created successfully.', data=item)


@router.put('/{item_id}', response_model=SteelResponse)
def update_steel(
    item_id: str,
    payload: SteelUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SteelResponse:
    item = steel_service.update_steel(db, item_id, payload, actor_id=current_user.id)
    return SteelResponse(message='Steel item updated successfully.', data=item)


@router.delete('/{item_id}', response_model=SteelResponse)
def delete_steel(
    item_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> SteelResponse:
    item = steel_service.delete_steel(db, item_id, actor_id=current_user.id)
    return SteelResponse(message='Steel item deactivated successfully.', data=item)
