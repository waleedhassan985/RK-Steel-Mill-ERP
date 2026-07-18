from __future__ import annotations

from datetime import UTC, date, datetime, timedelta
from decimal import Decimal
from statistics import pstdev

from sqlalchemy.orm import Session

from app.models.accounting import StockLedger
from app.repositories.inventory_repository import InventoryRepository
from app.schemas.accounting import StockAdjustmentCreate, StockAdjustmentLine
from app.schemas.inventory_engine import (
    CurrentStockItemOut,
    MovementAnalysisOut,
    MovementDailyPointOut,
    PhysicalCountCreate,
    PhysicalCountLineResult,
    PhysicalCountResult,
    StockAgingItemOut,
    StockLedgerOut,
    VelocityRankingItemOut,
)
from app.services.accounting_service import accounting_service


class InventoryService:
    def __init__(self, repository: InventoryRepository | None = None) -> None:
        self._repository = repository or InventoryRepository()

    def current_stock(self, db: Session) -> list[CurrentStockItemOut]:
        items = self._repository.list_active_steel_items(db)
        quantities = self._repository.stock_by_item(db)
        results = []
        for item in items:
            qty = Decimal(str(quantities.get(item.id, 0)))
            results.append(
                CurrentStockItemOut(
                    steel_item_id=item.id,
                    item_code=item.code,
                    item_name=item.name,
                    current_qty=qty,
                    unit=item.unit,
                    reorder_level=item.reorder_level,
                    status=self._stock_status(qty, item.reorder_level),
                )
            )
        return results

    def _stock_status(self, qty: Decimal, reorder_level: Decimal) -> str:
        if qty <= 0:
            return 'CRITICAL'
        if reorder_level > 0 and qty <= reorder_level:
            return 'LOW'
        return 'HEALTHY'

    def stock_aging(self, db: Session) -> list[StockAgingItemOut]:
        items = self._repository.list_active_steel_items(db)
        quantities = self._repository.stock_by_item(db)
        last_movements = self._repository.last_movement_date_by_item(db)
        now = datetime.now(tz=UTC)
        results = []
        for item in items:
            qty = Decimal(str(quantities.get(item.id, 0)))
            last_movement = last_movements.get(item.id)
            days_since = None
            category = 'NO_MOVEMENT'
            if last_movement is not None:
                reference = last_movement if last_movement.tzinfo else last_movement.replace(tzinfo=UTC)
                days_since = max((now - reference).days, 0)
                if days_since <= 7:
                    category = 'FRESH'
                elif days_since <= 30:
                    category = 'ACTIVE'
                elif days_since <= 90:
                    category = 'AGED'
                else:
                    category = 'STALE'
            results.append(
                StockAgingItemOut(
                    steel_item_id=item.id,
                    item_code=item.code,
                    item_name=item.name,
                    current_qty=qty,
                    last_movement_date=last_movement,
                    days_since_movement=days_since,
                    aging_category=category,
                )
            )
        return results

    def movement_analysis(self, db: Session, *, steel_item_id: str | None, days: int) -> MovementAnalysisOut:
        since = datetime.now(tz=UTC) - timedelta(days=days)
        total_inward, total_outward = self._repository.movement_totals(db, steel_item_id, since)
        daily = self._repository.daily_movement_series(db, steel_item_id, since)
        average_daily_outflow = total_outward / days if days else 0
        outflows = [row[2] for row in daily]
        movement_variance = pstdev(outflows) if len(outflows) > 1 else 0.0

        trend = 'STABLE'
        if len(daily) >= 2:
            midpoint = len(daily) // 2
            first_half = daily[:midpoint] or daily
            second_half = daily[midpoint:] or daily
            first_avg = sum(row[2] for row in first_half) / len(first_half)
            second_avg = sum(row[2] for row in second_half) / len(second_half)
            if first_avg == 0 and second_avg > 0:
                trend = 'INCREASING'
            elif first_avg > 0:
                change = (second_avg - first_avg) / first_avg
                if change > 0.1:
                    trend = 'INCREASING'
                elif change < -0.1:
                    trend = 'DECREASING'

        return MovementAnalysisOut(
            steel_item_id=steel_item_id,
            period_days=days,
            total_inward=Decimal(str(total_inward)),
            total_outward=Decimal(str(total_outward)),
            average_daily_outflow=Decimal(str(round(average_daily_outflow, 3))),
            movement_variance=Decimal(str(round(movement_variance, 3))),
            trend=trend,
        )

    def movement_series(self, db: Session, *, steel_item_id: str | None, days: int) -> list[MovementDailyPointOut]:
        since = datetime.now(tz=UTC) - timedelta(days=days)
        daily = self._repository.daily_movement_series(db, steel_item_id, since)
        return [
            MovementDailyPointOut(movement_date=row[0], inward=Decimal(str(row[1])), outward=Decimal(str(row[2])))
            for row in daily
        ]

    def velocity_ranking(self, db: Session, *, days: int) -> list[VelocityRankingItemOut]:
        since = datetime.now(tz=UTC) - timedelta(days=days)
        items = self._repository.list_active_steel_items(db)
        totals = self._repository.movement_totals_by_item(db, since)
        ranking = [
            VelocityRankingItemOut(
                steel_item_id=item.id,
                item_code=item.code,
                item_name=item.name,
                total_inward=Decimal(str(totals.get(item.id, (0, 0))[0])),
                total_outward=Decimal(str(totals.get(item.id, (0, 0))[1])),
            )
            for item in items
        ]
        ranking.sort(key=lambda row: row.total_outward, reverse=True)
        return ranking

    def physical_count(self, db: Session, payload: PhysicalCountCreate, *, actor_id: str | None = None) -> PhysicalCountResult:
        quantities = self._repository.stock_by_item(db)
        line_results = []
        adjustment_lines = []
        reasons = []
        for line in payload.items:
            system_qty = Decimal(str(quantities.get(line.steel_item_id, 0)))
            variance = line.physical_qty - system_qty
            line_results.append(
                PhysicalCountLineResult(
                    steel_item_id=line.steel_item_id,
                    system_qty=system_qty,
                    physical_qty=line.physical_qty,
                    variance=variance,
                )
            )
            if variance != 0:
                adjustment_lines.append(
                    StockAdjustmentLine(
                        steel_item_id=line.steel_item_id,
                        quantity_kg=abs(variance),
                        direction='in' if variance > 0 else 'out',
                    )
                )
                if line.reason_variance:
                    reasons.append(line.reason_variance)

        if not adjustment_lines:
            return PhysicalCountResult(document_id=None, document_no=None, lines=line_results)

        reason = 'Physical count reconciliation' + (f': {"; ".join(reasons)}' if reasons else '')
        adjustment = accounting_service.create_stock_adjustment(
            db,
            StockAdjustmentCreate(document_date=payload.count_date, reason=reason, lines=adjustment_lines),
            actor_id=actor_id,
        )
        return PhysicalCountResult(document_id=adjustment.id, document_no=adjustment.document_no, lines=line_results)

    def generate_ledger_snapshot(self, db: Session, ledger_date: date) -> list[StockLedgerOut]:
        """Aggregate that day's movements per item and upsert a StockLedger row.
        Opening balance is the stock-on-hand as of the end of the prior day."""
        day_start = datetime.combine(ledger_date, datetime.min.time(), tzinfo=UTC)
        day_end = day_start + timedelta(days=1)
        items = self._repository.list_active_steel_items(db)
        quantities = self._repository.stock_by_item(db)
        results = []
        for item in items:
            inward_today, outward_today = self._day_totals(db, item.id, day_start, day_end)
            opening = Decimal(str(self._balance_before(db, item.id, day_start, quantities.get(item.id, 0))))
            closing = opening + Decimal(str(inward_today)) - Decimal(str(outward_today))
            entry = StockLedger(
                steel_item_id=item.id,
                ledger_date=ledger_date,
                opening_balance=opening,
                inward_qty=Decimal(str(inward_today)),
                outward_qty=Decimal(str(outward_today)),
                closing_balance=closing,
            )
            saved = self._repository.upsert_ledger_snapshot(db, entry)
            results.append(StockLedgerOut.model_validate(saved))
        db.commit()
        return results

    def _day_totals(self, db: Session, steel_item_id: str, day_start: datetime, day_end: datetime) -> tuple[float, float]:
        inward_from_start, outward_from_start = self._repository.movement_totals(db, steel_item_id, day_start)
        inward_from_end, outward_from_end = self._repository.movement_totals(db, steel_item_id, day_end)
        return inward_from_start - inward_from_end, outward_from_start - outward_from_end

    def _balance_before(self, db: Session, steel_item_id: str, before: datetime, current_qty: float) -> float:
        inward_since, outward_since = self._repository.movement_totals(db, steel_item_id, before)
        return current_qty - inward_since + outward_since

    def list_ledger_snapshots(self, db: Session, *, steel_item_id: str | None = None) -> list[StockLedgerOut]:
        return [StockLedgerOut.model_validate(item) for item in self._repository.list_ledger_snapshots(db, steel_item_id=steel_item_id)]


inventory_service = InventoryService()
