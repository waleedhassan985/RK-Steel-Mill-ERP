from __future__ import annotations

from collections import defaultdict
from datetime import datetime
from decimal import Decimal
from typing import Literal

from sqlalchemy.orm import Session

from app.repositories.reports_repository import ReportsRepository
from app.schemas.inventory_engine import CurrentStockItemOut
from app.schemas.sales_purchase_reports import (
    GroupBy,
    RegisterGroupRow,
    RegisterReportOut,
    RegisterRow,
    TransactionReportRow,
)
from app.services.inventory_service import inventory_service


class ReportsService:
    def __init__(self, repository: ReportsRepository | None = None) -> None:
        self._repository = repository or ReportsRepository()

    def register(
        self,
        db: Session,
        document_type: Literal['sale', 'purchase'],
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
        party_id: str | None = None,
        steel_item_id: str | None = None,
        vehicle_no: str | None = None,
        group_by: GroupBy = 'none',
    ) -> RegisterReportOut:
        raw_rows = self._repository.register_rows(
            db,
            document_type,
            date_from=date_from,
            date_to=date_to,
            party_id=party_id,
            steel_item_id=steel_item_id,
            vehicle_no=vehicle_no,
        )

        rows = [
            RegisterRow(
                document_id=r[0],
                document_no=r[1],
                date=r[2],
                party_name=r[3],
                vehicle_no=r[4],
                driver_name=r[5],
                item_name=r[6],
                quantity_kg=r[8],
                rate=r[9],
                amount=r[10],
            )
            for r in raw_rows
        ]
        total_quantity = sum((row.quantity_kg for row in rows), Decimal('0'))
        total_amount = sum((row.amount for row in rows), Decimal('0'))

        if group_by == 'none':
            return RegisterReportOut(group_by=group_by, total_quantity=total_quantity, total_amount=total_amount, rows=rows)

        groups = self._group_rows(rows, group_by)
        return RegisterReportOut(group_by=group_by, total_quantity=total_quantity, total_amount=total_amount, groups=groups)

    def _group_rows(self, rows: list[RegisterRow], group_by: GroupBy) -> list[RegisterGroupRow]:
        buckets: dict[str, list[RegisterRow]] = defaultdict(list)
        for row in rows:
            key = self._group_key(row, group_by)
            buckets[key].append(row)

        groups = []
        for key, bucket in buckets.items():
            total_quantity = sum((r.quantity_kg for r in bucket), Decimal('0'))
            total_amount = sum((r.amount for r in bucket), Decimal('0'))
            average_rate = (total_amount / total_quantity) if total_quantity else Decimal('0')
            groups.append(
                RegisterGroupRow(
                    group_key=key,
                    document_count=len(bucket),
                    total_quantity=total_quantity,
                    total_amount=total_amount,
                    average_rate=average_rate,
                )
            )
        groups.sort(key=lambda g: g.group_key)
        return groups

    def _group_key(self, row: RegisterRow, group_by: GroupBy) -> str:
        if group_by == 'day':
            return row.date.date().isoformat()
        if group_by == 'month':
            return row.date.strftime('%Y-%m')
        if group_by == 'party':
            return row.party_name or 'Unknown'
        if group_by == 'item':
            return row.item_name or 'Unknown'
        if group_by == 'vehicle':
            return row.vehicle_no or 'Unknown'
        return 'All'

    def transactions(
        self,
        db: Session,
        *,
        date_from: datetime | None = None,
        date_to: datetime | None = None,
        search: str | None = None,
        steel_item_id: str | None = None,
        document_type: str | None = None,
        vehicle_no: str | None = None,
    ) -> list[TransactionReportRow]:
        rows = self._repository.transaction_rows(
            db,
            date_from=date_from,
            date_to=date_to,
            search=search,
            steel_item_id=steel_item_id,
            document_type=document_type,
            vehicle_no=vehicle_no,
        )
        return [
            TransactionReportRow(
                document_id=r[0],
                document_type=r[1],
                document_no=r[2],
                date=r[3],
                party_name=r[4],
                vehicle_no=r[5],
                item_name=None,
                quantity_kg=r[7],
                amount=r[8],
                status=r[6],
            )
            for r in rows
        ]

    def stock_report(self, db: Session, *, filter: Literal['all', 'low', 'zero', 'negative'] = 'all') -> list[CurrentStockItemOut]:
        items = inventory_service.current_stock(db)
        if filter == 'low':
            return [item for item in items if item.status == 'LOW']
        if filter == 'zero':
            return [item for item in items if item.current_qty == 0]
        if filter == 'negative':
            return [item for item in items if item.current_qty < 0]
        return items


reports_service = ReportsService()
