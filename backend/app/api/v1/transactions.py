from datetime import datetime

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.accounting import DocumentCreate, DocumentResponse
from app.services.accounting_service import accounting_service

router = APIRouter(tags=['transactions'])


def _list_response(message: str, data) -> DocumentResponse:
    return DocumentResponse(message=message, data=data)


def _list_documents(
    document_type: str,
    db: Session,
    *,
    date_from: datetime | None,
    date_to: datetime | None,
    search: str | None,
    steel_item_id: str | None,
    status: str | None,
    page: int,
    size: int,
):
    return accounting_service.list_documents(
        db,
        document_type,
        date_from=date_from,
        date_to=date_to,
        search=search,
        steel_item_id=steel_item_id,
        status=status,
        page=page,
        size=size,
    )


@router.get('/sales', response_model=DocumentResponse)
def list_sales(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    steel_item_id: str | None = Query(default=None),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('sale', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=steel_item_id, status=status, page=page, size=size)
    return _list_response('Sales loaded successfully.', data)


@router.post('/sales', response_model=DocumentResponse, status_code=201)
def create_sale(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Sale created successfully.', accounting_service.create_document(db, 'sale', payload, actor_id=current_user.id))


@router.get('/sales/{document_id}', response_model=DocumentResponse)
def get_sale(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Sale loaded successfully.', accounting_service.get_document(db, document_id))


@router.put('/sales/{document_id}', response_model=DocumentResponse)
def update_sale(document_id: str, payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    accounting_service.block_edit(db, document_id)


@router.delete('/sales/{document_id}', response_model=DocumentResponse)
def cancel_sale(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Sale cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))


@router.get('/purchases', response_model=DocumentResponse)
def list_purchases(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    steel_item_id: str | None = Query(default=None),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('purchase', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=steel_item_id, status=status, page=page, size=size)
    return _list_response('Purchases loaded successfully.', data)


@router.post('/purchases', response_model=DocumentResponse, status_code=201)
def create_purchase(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Purchase created successfully.', accounting_service.create_document(db, 'purchase', payload, actor_id=current_user.id))


@router.get('/purchases/{document_id}', response_model=DocumentResponse)
def get_purchase(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Purchase loaded successfully.', accounting_service.get_document(db, document_id))


@router.put('/purchases/{document_id}', response_model=DocumentResponse)
def update_purchase(document_id: str, payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    accounting_service.block_edit(db, document_id)


@router.delete('/purchases/{document_id}', response_model=DocumentResponse)
def cancel_purchase(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Purchase cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))


@router.get('/receipts', response_model=DocumentResponse)
def list_receipts(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('receipt', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
    return _list_response('Receipts loaded successfully.', data)


@router.post('/receipts', response_model=DocumentResponse, status_code=201)
def create_receipt(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Receipt created successfully.', accounting_service.create_document(db, 'receipt', payload, actor_id=current_user.id))


@router.get('/receipts/{document_id}', response_model=DocumentResponse)
def get_receipt(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Receipt loaded successfully.', accounting_service.get_document(db, document_id))


@router.delete('/receipts/{document_id}', response_model=DocumentResponse)
def cancel_receipt(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Receipt cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))


@router.get('/payments', response_model=DocumentResponse)
def list_payments(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('payment', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
    return _list_response('Payments loaded successfully.', data)


@router.post('/payments', response_model=DocumentResponse, status_code=201)
def create_payment(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Payment created successfully.', accounting_service.create_document(db, 'payment', payload, actor_id=current_user.id))


@router.get('/payments/{document_id}', response_model=DocumentResponse)
def get_payment(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Payment loaded successfully.', accounting_service.get_document(db, document_id))


@router.delete('/payments/{document_id}', response_model=DocumentResponse)
def cancel_payment(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Payment cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))


@router.get('/vouchers', response_model=DocumentResponse)
def list_vouchers(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('voucher', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
    return _list_response('Vouchers loaded successfully.', data)


@router.post('/vouchers', response_model=DocumentResponse, status_code=201)
def create_voucher(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Voucher created successfully.', accounting_service.create_document(db, 'voucher', payload, actor_id=current_user.id))


@router.get('/vouchers/{document_id}', response_model=DocumentResponse)
def get_voucher(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Voucher loaded successfully.', accounting_service.get_document(db, document_id))


@router.delete('/vouchers/{document_id}', response_model=DocumentResponse)
def cancel_voucher(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Voucher cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))


@router.get('/challans', response_model=DocumentResponse)
def list_challans(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('challan', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
    return _list_response('Challans loaded successfully.', data)


@router.post('/challans', response_model=DocumentResponse, status_code=201)
def create_challan(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Challan created successfully.', accounting_service.create_document(db, 'challan', payload, actor_id=current_user.id))


@router.get('/challans/{document_id}', response_model=DocumentResponse)
def get_challan(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Challan loaded successfully.', accounting_service.get_document(db, document_id))


@router.delete('/challans/{document_id}', response_model=DocumentResponse)
def cancel_challan(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Challan cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))


@router.get('/receiving', response_model=DocumentResponse)
def list_receiving(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    search: str | None = Query(default=None, max_length=150),
    status: str | None = Query(default=None, pattern='^(posted|cancelled)$'),
    page: int = Query(default=1, ge=1),
    size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> DocumentResponse:
    data = _list_documents('receiving', db, date_from=date_from, date_to=date_to, search=search, steel_item_id=None, status=status, page=page, size=size)
    return _list_response('Receiving loaded successfully.', data)


@router.post('/receiving', response_model=DocumentResponse, status_code=201)
def create_receiving(payload: DocumentCreate, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Receiving created successfully.', accounting_service.create_document(db, 'receiving', payload, actor_id=current_user.id))


@router.get('/receiving/{document_id}', response_model=DocumentResponse)
def get_receiving(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Receiving loaded successfully.', accounting_service.get_document(db, document_id))


@router.delete('/receiving/{document_id}', response_model=DocumentResponse)
def cancel_receiving(document_id: str, db: Session = Depends(get_db), current_user: User = Depends(get_current_user)) -> DocumentResponse:
    return _list_response('Receiving cancelled successfully.', accounting_service.cancel_document(db, document_id, actor_id=current_user.id))
