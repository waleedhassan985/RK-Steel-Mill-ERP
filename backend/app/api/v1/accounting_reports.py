from datetime import datetime

from fastapi import APIRouter, Depends, Query

from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.accounting_reports import AccountingReportsResponse
from app.services.accounting_reports_service import accounting_reports_service

router = APIRouter(prefix='/accounting', tags=['accounting reports'])


@router.get('/trial-balance', response_model=AccountingReportsResponse)
def trial_balance(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Trial balance loaded successfully.',
        data=accounting_reports_service.trial_balance(db),
    )


@router.get('/ledger-statement/{account_id}', response_model=AccountingReportsResponse)
def ledger_statement(
    account_id: str,
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Ledger statement loaded successfully.',
        data=accounting_reports_service.ledger_statement(db, account_id, date_from=date_from, date_to=date_to),
    )


@router.get('/cash-book', response_model=AccountingReportsResponse)
def cash_book(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Cash book loaded successfully.',
        data=accounting_reports_service.cash_book(db, date_from=date_from, date_to=date_to),
    )


@router.get('/bank-book', response_model=AccountingReportsResponse)
def bank_book(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Bank book loaded successfully.',
        data=accounting_reports_service.bank_book(db, date_from=date_from, date_to=date_to),
    )


@router.get('/credit-book', response_model=AccountingReportsResponse)
def credit_book(
    date_from: datetime | None = Query(default=None),
    date_to: datetime | None = Query(default=None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Credit book loaded successfully.',
        data=accounting_reports_service.credit_book(db, date_from=date_from, date_to=date_to),
    )


@router.get('/receivables', response_model=AccountingReportsResponse)
def outstanding_receivables(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Outstanding receivables loaded successfully.',
        data=accounting_reports_service.outstanding_receivables(db),
    )


@router.get('/payables', response_model=AccountingReportsResponse)
def outstanding_payables(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Outstanding payables loaded successfully.',
        data=accounting_reports_service.outstanding_payables(db),
    )


@router.get('/reconciliation', response_model=AccountingReportsResponse)
def reconciliation(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> AccountingReportsResponse:
    return AccountingReportsResponse(
        message='Reconciliation check completed.',
        data=accounting_reports_service.reconciliation(db),
    )
