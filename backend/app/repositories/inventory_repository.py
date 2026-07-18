from __future__ import annotations

from datetime import date, datetime

from sqlalchemy import case, func, select
from sqlalchemy.orm import Session

from app.models.accounting import StockLedger, StockTransaction
from app.models.steel import SteelItem


class InventoryRepository:
    def list_active_steel_items(self, db: Session) -> list[SteelItem]:
        query = select(SteelItem).where(SteelItem.is_active.is_(True)).order_by(SteelItem.name.asc())
        return list(db.scalars(query).all())

    def get_steel_item(self, db: Session, steel_item_id: str) -> SteelItem | None:
        return db.get(SteelItem, steel_item_id)

    def stock_by_item(self, db: Session) -> dict[str, float]:
        signed_quantity = case(
            (StockTransaction.direction == 'in', StockTransaction.quantity_kg),
            else_=-StockTransaction.quantity_kg,
        )
        query = (
            select(StockTransaction.steel_item_id, func.sum(signed_quantity))
            .where(StockTransaction.steel_item_id.is_not(None))
            .group_by(StockTransaction.steel_item_id)
        )
        return {row[0]: float(row[1] or 0) for row in db.execute(query).all()}

    def last_movement_date_by_item(self, db: Session) -> dict[str, datetime]:
        query = (
            select(StockTransaction.steel_item_id, func.max(StockTransaction.transaction_date))
            .where(StockTransaction.steel_item_id.is_not(None))
            .group_by(StockTransaction.steel_item_id)
        )
        return {row[0]: row[1] for row in db.execute(query).all()}

    def movement_totals(self, db: Session, steel_item_id: str | None, since: datetime) -> tuple[float, float]:
        query = select(
            func.coalesce(func.sum(case((StockTransaction.direction == 'in', StockTransaction.quantity_kg), else_=0)), 0),
            func.coalesce(func.sum(case((StockTransaction.direction == 'out', StockTransaction.quantity_kg), else_=0)), 0),
        ).where(StockTransaction.transaction_date >= since)
        if steel_item_id:
            query = query.where(StockTransaction.steel_item_id == steel_item_id)
        inward, outward = db.execute(query).one()
        return float(inward or 0), float(outward or 0)

    def movement_totals_by_item(self, db: Session, since: datetime) -> dict[str, tuple[float, float]]:
        query = (
            select(
                StockTransaction.steel_item_id,
                func.coalesce(func.sum(case((StockTransaction.direction == 'in', StockTransaction.quantity_kg), else_=0)), 0),
                func.coalesce(func.sum(case((StockTransaction.direction == 'out', StockTransaction.quantity_kg), else_=0)), 0),
            )
            .where(StockTransaction.transaction_date >= since, StockTransaction.steel_item_id.is_not(None))
            .group_by(StockTransaction.steel_item_id)
        )
        return {row[0]: (float(row[1] or 0), float(row[2] or 0)) for row in db.execute(query).all()}

    def daily_movement_series(self, db: Session, steel_item_id: str | None, since: datetime) -> list[tuple[date, float, float]]:
        day_col = func.date(StockTransaction.transaction_date)
        query = (
            select(
                day_col.label('movement_date'),
                func.coalesce(func.sum(case((StockTransaction.direction == 'in', StockTransaction.quantity_kg), else_=0)), 0),
                func.coalesce(func.sum(case((StockTransaction.direction == 'out', StockTransaction.quantity_kg), else_=0)), 0),
            )
            .where(StockTransaction.transaction_date >= since)
            .group_by(day_col)
            .order_by(day_col.asc())
        )
        if steel_item_id:
            query = query.where(StockTransaction.steel_item_id == steel_item_id)
        rows = db.execute(query).all()
        return [(row[0] if isinstance(row[0], date) else date.fromisoformat(str(row[0])), float(row[1] or 0), float(row[2] or 0)) for row in rows]

    def upsert_ledger_snapshot(self, db: Session, entry: StockLedger) -> StockLedger:
        existing = db.scalar(
            select(StockLedger).where(
                StockLedger.steel_item_id == entry.steel_item_id,
                StockLedger.ledger_date == entry.ledger_date,
            )
        )
        if existing is not None:
            existing.opening_balance = entry.opening_balance
            existing.inward_qty = entry.inward_qty
            existing.outward_qty = entry.outward_qty
            existing.closing_balance = entry.closing_balance
            db.add(existing)
            db.flush()
            return existing
        db.add(entry)
        db.flush()
        return entry

    def list_ledger_snapshots(self, db: Session, *, steel_item_id: str | None = None) -> list[StockLedger]:
        query = select(StockLedger).order_by(StockLedger.ledger_date.desc())
        if steel_item_id:
            query = query.where(StockLedger.steel_item_id == steel_item_id)
        return list(db.scalars(query).all())
