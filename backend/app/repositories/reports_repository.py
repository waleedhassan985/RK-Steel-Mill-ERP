from __future__ import annotations

from datetime import datetime

from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.models.accounting import FinancialDocument, FinancialDocumentLine


class ReportsRepository:
    def register_rows(
        self,
        db: Session,
        document_type: str,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
        party_id: str | None = None,
        steel_item_id: str | None = None,
        vehicle_no: str | None = None,
    ) -> list[tuple]:
        query = (
            select(
                FinancialDocument.id,
                FinancialDocument.document_no,
                FinancialDocument.document_date,
                FinancialDocument.party_name,
                FinancialDocument.vehicle_no,
                FinancialDocument.driver_name,
                FinancialDocumentLine.legacy_item_name,
                FinancialDocumentLine.steel_item_id,
                FinancialDocumentLine.quantity_kg,
                FinancialDocumentLine.rate,
                FinancialDocumentLine.amount,
            )
            .join(FinancialDocumentLine, FinancialDocumentLine.document_id == FinancialDocument.id)
            .where(FinancialDocument.document_type == document_type, FinancialDocument.status == 'posted')
        )
        if date_from is not None:
            query = query.where(FinancialDocument.document_date >= date_from)
        if date_to is not None:
            query = query.where(FinancialDocument.document_date <= date_to)
        if party_id is not None:
            query = query.where((FinancialDocument.customer_id == party_id) | (FinancialDocument.supplier_id == party_id))
        if steel_item_id is not None:
            query = query.where(FinancialDocumentLine.steel_item_id == steel_item_id)
        if vehicle_no:
            query = query.where(FinancialDocument.vehicle_no == vehicle_no)

        query = query.order_by(FinancialDocument.document_date.asc())
        return list(db.execute(query).all())

    def transaction_rows(
        self,
        db: Session,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
        search: str | None = None,
        steel_item_id: str | None = None,
        document_type: str | None = None,
        vehicle_no: str | None = None,
    ) -> list[tuple]:
        query = (
            select(
                FinancialDocument.id,
                FinancialDocument.document_type,
                FinancialDocument.document_no,
                FinancialDocument.document_date,
                FinancialDocument.party_name,
                FinancialDocument.vehicle_no,
                FinancialDocument.status,
                FinancialDocument.total_quantity,
                FinancialDocument.total_amount,
            )
        )
        conditions = []
        if date_from is not None:
            conditions.append(FinancialDocument.document_date >= date_from)
        if date_to is not None:
            conditions.append(FinancialDocument.document_date <= date_to)
        if document_type:
            conditions.append(FinancialDocument.document_type == document_type)
        if vehicle_no:
            conditions.append(FinancialDocument.vehicle_no == vehicle_no)
        if search:
            like = f'%{search.lower()}%'
            conditions.append(
                func.lower(FinancialDocument.document_no).like(like)
                | func.lower(func.coalesce(FinancialDocument.party_name, '')).like(like)
            )
        if steel_item_id:
            matching_ids = select(FinancialDocumentLine.document_id).where(
                FinancialDocumentLine.steel_item_id == steel_item_id
            ).distinct()
            conditions.append(FinancialDocument.id.in_(matching_ids))

        query = query.where(*conditions).order_by(FinancialDocument.document_date.desc())
        return list(db.execute(query).all())
