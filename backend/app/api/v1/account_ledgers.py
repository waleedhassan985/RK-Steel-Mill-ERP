from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.accounting import AccountLedgerCreate, AccountLedgerOut, AccountLedgerUpdate, DocumentResponse
from app.services.accounting_service import accounting_service

router = APIRouter(prefix='/account-ledgers', tags=['account ledgers'])


@router.get('', response_model=DocumentResponse)
def list_ledgers(
    search: str | None = Query(default=None, max_length=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = accounting_service.list_ledgers(db, search=search)
    return DocumentResponse(message='Account ledgers loaded successfully.', data=data)


@router.post('', response_model=DocumentResponse, status_code=201)
def create_ledger(
    payload: AccountLedgerCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    item = accounting_service.create_ledger(db, payload, actor_id=current_user.id)
    return DocumentResponse(message='Account ledger created successfully.', data=item)


@router.get('/{ledger_id}', response_model=DocumentResponse)
def get_ledger(
    ledger_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    item = accounting_service.get_ledger(db, ledger_id)
    return DocumentResponse(message='Account ledger loaded successfully.', data=item)


@router.put('/{ledger_id}', response_model=DocumentResponse)
def update_ledger(
    ledger_id: str,
    payload: AccountLedgerUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    item = accounting_service.update_ledger(db, ledger_id, payload, actor_id=current_user.id)
    return DocumentResponse(message='Account ledger updated successfully.', data=item)


@router.delete('/{ledger_id}', response_model=DocumentResponse)
def delete_ledger(
    ledger_id: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    item = accounting_service.delete_ledger(db, ledger_id, actor_id=current_user.id)
    return DocumentResponse(message='Account ledger deactivated successfully.', data=item)