from __future__ import annotations

from collections.abc import Iterable

from sqlalchemy import Select, func, or_, select
from sqlalchemy.orm import Session

from app.models.steel import SteelItem

_ALLOWED_SORT_COLUMNS = {
    'code': SteelItem.code,
    'name': SteelItem.name,
    'category': SteelItem.category,
    'unit': SteelItem.unit,
    'legacy_sr_no': SteelItem.legacy_sr_no,
    'created_at': SteelItem.created_at,
    'updated_at': SteelItem.updated_at,
}


class SteelRepository:
    def build_query(
        self,
        *,
        search: str | None = None,
        category: str | None = None,
        status: str = 'all',
    ) -> Select[tuple[SteelItem]]:
        query = select(SteelItem)
        conditions = []

        if search:
            term = f'%{search.lower()}%'
            conditions.append(
                or_(
                    func.lower(SteelItem.code).like(term),
                    func.lower(SteelItem.name).like(term),
                    func.lower(func.coalesce(SteelItem.category, '')).like(term),
                    func.lower(func.coalesce(SteelItem.unit, '')).like(term),
                    func.lower(func.coalesce(SteelItem.description, '')).like(term),
                )
            )

        if category:
            conditions.append(func.lower(func.coalesce(SteelItem.category, '')) == category.lower())

        normalized_status = status.lower()
        if normalized_status == 'active':
            conditions.append(SteelItem.is_active.is_(True))
        elif normalized_status == 'inactive':
            conditions.append(SteelItem.is_active.is_(False))

        for condition in conditions:
            query = query.where(condition)

        return query

    def list(
        self,
        db: Session,
        *,
        search: str | None = None,
        category: str | None = None,
        status: str = 'all',
        page: int = 1,
        size: int = 10,
        sort_by: str = 'name',
        sort_order: str = 'asc',
    ) -> tuple[list[SteelItem], int]:
        query = self.build_query(search=search, category=category, status=status)
        sort_column = _ALLOWED_SORT_COLUMNS[sort_by]
        if sort_order.lower() == 'desc':
            query = query.order_by(sort_column.desc(), SteelItem.name.asc())
        else:
            query = query.order_by(sort_column.asc(), SteelItem.name.asc())

        count_query = select(func.count()).select_from(query.order_by(None).subquery())
        total = db.scalar(count_query) or 0
        items = list(db.scalars(query.offset((page - 1) * size).limit(size)).all())
        return items, total

    def get_by_id(self, db: Session, item_id: str) -> SteelItem | None:
        return db.get(SteelItem, item_id)

    def find_duplicate(
        self,
        db: Session,
        *,
        code: str,
        name: str,
        exclude_id: str | None = None,
    ) -> SteelItem | None:
        query = select(SteelItem).where(
            or_(
                func.lower(SteelItem.code) == code.lower(),
                func.lower(SteelItem.name) == name.lower(),
            )
        )
        if exclude_id is not None:
            query = query.where(SteelItem.id != exclude_id)
        return db.scalars(query).first()

    def add(self, db: Session, item: SteelItem) -> SteelItem:
        db.add(item)
        db.flush()
        return item

    def delete(self, db: Session, item: SteelItem) -> SteelItem:
        item.is_active = False
        db.add(item)
        db.flush()
        return item
