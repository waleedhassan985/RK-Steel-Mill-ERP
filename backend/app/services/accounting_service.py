from __future__ import annotations

import random
import time
from datetime import datetime
from decimal import Decimal

from fastapi import HTTPException, status as http_status
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.models.accounting import AccountLedger, FinancialDocument, FinancialDocumentLine, LedgerEntry, StockTransaction
from app.repositories.accounting_repository import AccountingRepository
from app.schemas.accounting import (
    AccountLedgerCreate,
    AccountLedgerOut,
    AccountLedgerUpdate,
    DocumentCreate,
    DocumentListData,
    DocumentOut,
    DocumentLineOut,
    LedgerEntryOut,
    StockAdjustmentCreate,
    StockMovementOut,
)
from app.services.accounting_reports_service import accounting_reports_service


class AccountingService:
    def __init__(self, repository: AccountingRepository | None = None) -> None:
        self._repository = repository or AccountingRepository()

    def list_ledgers(self, db: Session, *, search: str | None = None) -> list[AccountLedgerOut]:
        return [AccountLedgerOut.model_validate(item) for item in self._repository.list_ledgers(db, search=search)]

    def get_ledger(self, db: Session, ledger_id: str) -> AccountLedgerOut:
        ledger = self._repository.get_ledger(db, ledger_id)
        if ledger is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Account ledger not found.')
        return AccountLedgerOut.model_validate(ledger)

    def create_ledger(self, db: Session, payload: AccountLedgerCreate, *, actor_id: str | None = None) -> AccountLedgerOut:
        ledger = AccountLedger(**payload.model_dump(), created_by=actor_id, updated_by=actor_id)
        self._repository.add_ledger(db, ledger)
        db.commit()
        db.refresh(ledger)
        return AccountLedgerOut.model_validate(ledger)

    def update_ledger(self, db: Session, ledger_id: str, payload: AccountLedgerUpdate, *, actor_id: str | None = None) -> AccountLedgerOut:
        ledger = self._repository.get_ledger(db, ledger_id)
        if ledger is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Account ledger not found.')
        # Business rule (06_BUSINESS_RULES.md, "Opening Balance Rules"): opening
        # balance can only be entered once. Once it's non-zero, block further
        # changes rather than letting it drift from a value ledger entries
        # were already computed against.
        update_data = payload.model_dump(exclude_unset=True)
        if 'opening_balance' in update_data and ledger.opening_balance != 0 and update_data['opening_balance'] != ledger.opening_balance:
            raise HTTPException(
                status_code=http_status.HTTP_400_BAD_REQUEST,
                detail='Opening balance has already been set and cannot be changed.',
            )
        for field, value in update_data.items():
            setattr(ledger, field, value)
        ledger.updated_by = actor_id
        db.add(ledger)
        db.commit()
        db.refresh(ledger)
        return AccountLedgerOut.model_validate(ledger)

    def delete_ledger(self, db: Session, ledger_id: str, *, actor_id: str | None = None) -> AccountLedgerOut:
        ledger = self._repository.get_ledger(db, ledger_id)
        if ledger is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Account ledger not found.')
        ledger.is_active = False
        ledger.updated_by = actor_id
        db.commit()
        db.refresh(ledger)
        return AccountLedgerOut.model_validate(ledger)

    def create_document(self, db: Session, document_type: str, payload: DocumentCreate, *, actor_id: str | None = None) -> DocumentOut:
        self._validate_document(db, document_type, payload)

        if document_type == 'sale':
            requested_quantity = sum((Decimal(line.quantity_kg) for line in payload.lines), Decimal('0'))
            if self.current_stock(db) < float(requested_quantity):
                raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Insufficient stock.')

        def _build(document_no: str) -> DocumentOut:
            document = FinancialDocument(
                document_type=document_type,
                document_no=document_no,
                document_date=payload.document_date,
                customer_id=payload.customer_id,
                supplier_id=payload.supplier_id,
                account_ledger_id=payload.account_ledger_id,
                party_name=payload.party_name,
                reference_no=payload.reference_no,
                vehicle_no=payload.vehicle_no,
                driver_name=payload.driver_name,
                description=payload.description,
                payment_method=payload.payment_method,
                created_by=actor_id,
                updated_by=actor_id,
                status='posted',
            )
            document.lines = [
                FinancialDocumentLine(
                    line_no=line.line_no,
                    steel_item_id=line.steel_item_id,
                    legacy_item_name=line.legacy_item_name,
                    description=line.description,
                    quantity_kg=line.quantity_kg,
                    rate=line.rate,
                    amount=line.amount,
                )
                for line in payload.lines
            ]

            self._repository.add_document(db, document)
            stock_transactions, ledger_entries = self._build_postings(document_type, document_no, document, actor_id)
            if stock_transactions:
                self._repository.add_stock_transactions(db, stock_transactions)
            if ledger_entries:
                self._repository.add_ledger_entries(db, ledger_entries)
            db.commit()
            db.refresh(document)
            return self._document_out(document)

        return self._create_with_document_no_retry(db, document_type, payload.document_no, _build)

    def _create_with_document_no_retry(self, db: Session, document_type: str, explicit_no: str | None, build):
        """`_generate_document_no` reads a count and increments it, which races
        under concurrent requests: two callers can read the same count and
        both try to insert the same document_no. Retry with a freshly
        recomputed number on collision rather than 500ing — but only when we
        picked the number ourselves; an explicit caller-supplied number that
        collides is a real conflict, not something to silently renumber."""
        max_attempts = 1 if explicit_no else 20
        last_error: IntegrityError | None = None
        for attempt in range(max_attempts):
            if attempt > 0:
                # Small jittered backoff so retrying callers don't keep
                # colliding with each other on the same next-count value.
                time.sleep(random.uniform(0.005, 0.02) * attempt)
            document_no = explicit_no or self._generate_document_no(document_type, db)
            try:
                return build(document_no)
            except IntegrityError as exc:
                db.rollback()
                last_error = exc
        raise HTTPException(
            status_code=http_status.HTTP_409_CONFLICT,
            detail='Document number conflict. Please retry.',
        ) from last_error

    def list_documents(
        self,
        db: Session,
        document_type: str,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
        search: str | None = None,
        steel_item_id: str | None = None,
        status: str | None = None,
        page: int = 1,
        size: int = 20,
    ) -> DocumentListData:
        documents, total = self._repository.list_documents(
            db,
            document_type=document_type,
            date_from=date_from,
            date_to=date_to,
            search=search,
            steel_item_id=steel_item_id,
            status=status,
            page=page,
            size=size,
        )
        total_pages = (total + size - 1) // size if size else 1
        return DocumentListData(
            items=[self._document_out(document) for document in documents],
            total=total,
            page=page,
            size=size,
            total_pages=max(total_pages, 1),
        )

    def get_document(self, db: Session, document_id: str) -> DocumentOut:
        document = self._repository.get_document(db, document_id)
        if document is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Document not found.')
        return self._document_out(document)

    def block_edit(self, db: Session, document_id: str) -> None:
        document = self._repository.get_document(db, document_id)
        if document is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Document not found.')
        raise HTTPException(
            status_code=http_status.HTTP_400_BAD_REQUEST,
            detail='Posted transactions cannot be edited directly. Cancel this transaction and create a new one instead.',
        )

    def cancel_document(self, db: Session, document_id: str, *, actor_id: str | None = None) -> DocumentOut:
        document = self._repository.get_document(db, document_id)
        if document is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Document not found.')
        if document.status == 'cancelled':
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Transaction is already cancelled.')

        stock_transactions = self._repository.stock_transactions_for_document(db, document.id)
        ledger_entries = self._repository.ledger_entries_for_document(db, document.id)

        reversal_stock = [
            StockTransaction(
                document_id=t.document_id,
                document_type=t.document_type,
                document_no=t.document_no,
                transaction_type=f'{t.transaction_type}_REVERSAL',
                transaction_date=t.transaction_date,
                steel_item_id=t.steel_item_id,
                legacy_item_name=t.legacy_item_name,
                party_name=t.party_name,
                quantity_kg=t.quantity_kg,
                direction='out' if t.direction == 'in' else 'in',
                vehicle_no=t.vehicle_no,
                description=f'Cancellation reversal of {t.document_no}',
            )
            for t in stock_transactions
        ]
        reversal_ledger = [
            LedgerEntry(
                document_id=e.document_id,
                account_ledger_id=e.account_ledger_id,
                ledger_name=e.ledger_name,
                entry_type='credit' if e.entry_type == 'debit' else 'debit',
                amount=e.amount,
                narration=f'Cancellation reversal of {document.document_no}',
            )
            for e in ledger_entries
        ]

        if reversal_stock:
            self._repository.add_stock_transactions(db, reversal_stock)
        if reversal_ledger:
            self._repository.add_ledger_entries(db, reversal_ledger)

        document.status = 'cancelled'
        document.updated_by = actor_id
        db.commit()
        db.refresh(document)
        return self._document_out(document)

    def create_stock_adjustment(self, db: Session, payload: StockAdjustmentCreate, *, actor_id: str | None = None) -> DocumentOut:
        def _build(document_no: str) -> DocumentOut:
            document = FinancialDocument(
                document_type='adjustment',
                document_no=document_no,
                document_date=payload.document_date,
                party_name=payload.user_name,
                description=payload.reason,
                created_by=actor_id,
                updated_by=actor_id,
                status='posted',
            )
            document.lines = [
                FinancialDocumentLine(
                    line_no=index + 1,
                    steel_item_id=line.steel_item_id,
                    legacy_item_name=line.legacy_item_name,
                    description=payload.reason,
                    quantity_kg=line.quantity_kg,
                    rate=Decimal('0'),
                    amount=Decimal('0'),
                )
                for index, line in enumerate(payload.lines)
            ]

            document.total_quantity = sum((Decimal(line.quantity_kg) for line in payload.lines), Decimal('0'))
            document.total_amount = Decimal('0')

            self._repository.add_document(db, document)

            stock_transactions = [
                StockTransaction(
                    document_id=document.id,
                    document_type='adjustment',
                    document_no=document_no,
                    transaction_type='ADJUSTMENT',
                    transaction_date=payload.document_date,
                    steel_item_id=line.steel_item_id,
                    legacy_item_name=line.legacy_item_name,
                    party_name=payload.user_name,
                    quantity_kg=line.quantity_kg,
                    direction=line.direction,
                    description=payload.reason,
                )
                for line in payload.lines
            ]
            self._repository.add_stock_transactions(db, stock_transactions)
            db.commit()
            db.refresh(document)
            return self._document_out(document)

        return self._create_with_document_no_retry(db, 'adjustment', None, _build)

    def stock_history(self, db: Session, steel_item_id: str | None = None, *, document_type: str | None = None) -> list[StockMovementOut]:
        return [
            StockMovementOut.model_validate(item)
            for item in self._repository.stock_history(db, steel_item_id=steel_item_id, document_type=document_type)
        ]

    def current_stock(self, db: Session, steel_item_id: str | None = None) -> float:
        return self._repository.stock_on_hand(db, steel_item_id=steel_item_id)

    def ledger_entries(self, db: Session, ledger_id: str | None = None) -> list[LedgerEntryOut]:
        return [LedgerEntryOut.model_validate(item) for item in self._repository.ledger_entries(db, ledger_id=ledger_id)]

    def _document_out(self, document: FinancialDocument) -> DocumentOut:
        return DocumentOut(
            id=document.id,
            document_type=document.document_type,
            document_no=document.document_no,
            document_date=document.document_date,
            customer_id=document.customer_id,
            supplier_id=document.supplier_id,
            account_ledger_id=document.account_ledger_id,
            party_name=document.party_name,
            reference_no=document.reference_no,
            vehicle_no=document.vehicle_no,
            driver_name=document.driver_name,
            description=document.description,
            notes=None,
            status=document.status,
            total_quantity=document.total_quantity,
            total_amount=document.total_amount,
            created_at=document.created_at,
            updated_at=document.updated_at,
            created_by=document.created_by,
            updated_by=document.updated_by,
            is_active=document.is_active,
            lines=[
                DocumentLineOut(
                    id=line.id,
                    document_id=line.document_id,
                    line_no=line.line_no,
                    steel_item_id=line.steel_item_id,
                    legacy_item_name=line.legacy_item_name,
                    description=line.description,
                    quantity_kg=line.quantity_kg,
                    rate=line.rate,
                    amount=line.amount,
                    created_at=line.created_at,
                    updated_at=line.updated_at,
                )
                for line in document.lines
            ],
        )

    def _validate_document(self, db: Session, document_type: str, payload: DocumentCreate) -> None:
        if not payload.lines:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='At least one line is required.')
        if document_type == 'sale' and not payload.customer_id:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Customer is required for sale.')
        if document_type == 'purchase' and not payload.supplier_id:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Supplier is required for purchase.')
        if document_type in {'receipt', 'payment', 'voucher'} and not payload.account_ledger_id:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Account ledger is required.')
        if document_type == 'voucher':
            # Business rule (06_BUSINESS_RULES.md, "Voucher Rules"): debit total
            # must equal credit total. Lines alternate debit (odd line_no) /
            # credit (even line_no) — see _voucher_entries.
            debit_total = sum((line.amount for line in payload.lines if line.line_no % 2 == 1), Decimal('0'))
            credit_total = sum((line.amount for line in payload.lines if line.line_no % 2 == 0), Decimal('0'))
            if debit_total <= 0 or debit_total != credit_total:
                raise HTTPException(
                    status_code=http_status.HTTP_400_BAD_REQUEST,
                    detail='Voucher must balance: debit total must equal credit total.',
                )
        if document_type in {'receipt', 'payment'} and payload.account_ledger_id and not payload.allow_overpayment:
            total_amount = sum((line.amount for line in payload.lines), Decimal('0'))
            category = 'customer' if document_type == 'receipt' else 'supplier'
            outstanding = accounting_reports_service.account_outstanding_balance(
                db, payload.account_ledger_id, category=category
            )
            if total_amount > outstanding:
                label = 'receivable' if document_type == 'receipt' else 'payable'
                raise HTTPException(
                    status_code=http_status.HTTP_400_BAD_REQUEST,
                    detail=f'{document_type.capitalize()} of {total_amount} exceeds the outstanding {label} balance of {outstanding}. Set allow_overpayment to override.',
                )

    def _generate_document_no(self, document_type: str, db: Session) -> str:
        prefix = document_type.upper()[:3]
        _, total = self._repository.list_documents(db, document_type=document_type, page=1, size=1)
        return f'{prefix}-{total + 1:05d}'

    def _build_postings(self, document_type: str, document_no: str, document: FinancialDocument, actor_id: str | None):
        stock_transactions: list[StockTransaction] = []
        ledger_entries: list[LedgerEntry] = []
        total_quantity = Decimal('0')
        total_amount = Decimal('0')

        for line in document.lines:
            total_quantity += Decimal(line.quantity_kg)
            total_amount += Decimal(line.amount)

            if document_type in {'sale', 'purchase'}:
                direction = 'out' if document_type == 'sale' else 'in'
                quantity = Decimal(line.quantity_kg)
                stock_transactions.append(
                    StockTransaction(
                        document_id=document.id,
                        document_type=document_type,
                        document_no=document_no,
                        transaction_type=document_type.upper(),
                        transaction_date=document.document_date,
                        steel_item_id=line.steel_item_id,
                        legacy_item_name=line.legacy_item_name,
                        party_name=document.party_name,
                        quantity_kg=quantity,
                        direction=direction,
                        vehicle_no=document.vehicle_no,
                        description=line.description or document.description,
                    )
                )

        if document_type == 'sale' and document.customer_id:
            ledger_entries.extend(self._sale_entries(document, document_no, total_amount))
        elif document_type == 'purchase' and document.supplier_id:
            ledger_entries.extend(self._purchase_entries(document, document_no, total_amount))
        elif document_type == 'receipt':
            ledger_entries.extend(self._receipt_entries(document, document_no, total_amount))
        elif document_type == 'payment':
            ledger_entries.extend(self._payment_entries(document, document_no, total_amount))
        elif document_type == 'voucher':
            ledger_entries.extend(self._voucher_entries(document, document_no))

        document.total_quantity = total_quantity
        document.total_amount = total_amount
        return stock_transactions, ledger_entries

    def _sale_entries(self, document: FinancialDocument, document_no: str, total_amount: Decimal) -> list[LedgerEntry]:
        return [
            LedgerEntry(document_id=document.id, account_ledger_id=document.account_ledger_id, ledger_name=document.party_name or 'Customer', entry_type='debit', amount=total_amount, narration=f'Sale {document_no}'),
            LedgerEntry(document_id=document.id, ledger_name='Sales', entry_type='credit', amount=total_amount, narration=f'Sale {document_no}'),
        ]

    def _purchase_entries(self, document: FinancialDocument, document_no: str, total_amount: Decimal) -> list[LedgerEntry]:
        return [
            LedgerEntry(document_id=document.id, account_ledger_id=document.account_ledger_id, ledger_name=document.party_name or 'Supplier', entry_type='credit', amount=total_amount, narration=f'Purchase {document_no}'),
            LedgerEntry(document_id=document.id, ledger_name='Purchases', entry_type='debit', amount=total_amount, narration=f'Purchase {document_no}'),
        ]

    def _receipt_entries(self, document: FinancialDocument, document_no: str, total_amount: Decimal) -> list[LedgerEntry]:
        fund_account = 'Bank' if document.payment_method == 'bank' else 'Cash'
        return [
            LedgerEntry(document_id=document.id, account_ledger_id=document.account_ledger_id, ledger_name=document.party_name or 'Customer', entry_type='credit', amount=total_amount, narration=f'Receipt {document_no}'),
            LedgerEntry(document_id=document.id, ledger_name=fund_account, entry_type='debit', amount=total_amount, narration=f'Receipt {document_no}'),
        ]

    def _payment_entries(self, document: FinancialDocument, document_no: str, total_amount: Decimal) -> list[LedgerEntry]:
        fund_account = 'Bank' if document.payment_method == 'bank' else 'Cash'
        return [
            LedgerEntry(document_id=document.id, account_ledger_id=document.account_ledger_id, ledger_name=document.party_name or 'Supplier', entry_type='debit', amount=total_amount, narration=f'Payment {document_no}'),
            LedgerEntry(document_id=document.id, ledger_name=fund_account, entry_type='credit', amount=total_amount, narration=f'Payment {document_no}'),
        ]

    def _voucher_entries(self, document: FinancialDocument, document_no: str) -> list[LedgerEntry]:
        entries: list[LedgerEntry] = []
        for line in document.lines:
            entry_type = 'debit' if line.line_no % 2 == 1 else 'credit'
            entries.append(
                LedgerEntry(
                    document_id=document.id,
                    account_ledger_id=document.account_ledger_id,
                    ledger_name=document.party_name or 'Voucher Account',
                    entry_type=entry_type,
                    amount=Decimal(line.amount),
                    narration=f'Voucher {document_no}',
                )
            )
        return entries


accounting_service = AccountingService()