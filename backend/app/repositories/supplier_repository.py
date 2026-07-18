from __future__ import annotations

from sqlalchemy import Select, func, or_, select
from sqlalchemy.orm import Session

from app.models.supplier import Supplier

_ALLOWED_SORT_COLUMNS = {
    'name': Supplier.name,
    'mobile': Supplier.mobile,
    'phone': Supplier.phone,
    'created_at': Supplier.created_at,
    'updated_at': Supplier.updated_at,
}


class SupplierRepository:
    def build_query(self, *, search: str | None = None, status: str = 'all') -> Select[tuple[Supplier]]:
        query = select(Supplier)
        conditions = []

        if search:
            term = f'%{search.lower()}%'
            conditions.append(
                or_(
                    func.lower(Supplier.name).like(term),
                    func.lower(Supplier.mobile).like(term),
                    func.lower(func.coalesce(Supplier.phone, '')).like(term),
                    func.lower(func.coalesce(Supplier.address, '')).like(term),
                )
            )

        normalized_status = status.lower()
        if normalized_status == 'active':
            conditions.append(Supplier.is_active.is_(True))
        elif normalized_status == 'inactive':
            conditions.append(Supplier.is_active.is_(False))

        for condition in conditions:
            query = query.where(condition)

        return query

    def list(
        self,
        db: Session,
        *,
        search: str | None = None,
        status: str = 'all',
        page: int = 1,
        size: int = 10,
        sort_by: str = 'name',
        sort_order: str = 'asc',
    ) -> tuple[list[Supplier], int]:
        query = self.build_query(search=search, status=status)
        sort_column = _ALLOWED_SORT_COLUMNS[sort_by]
        if sort_order.lower() == 'desc':
            query = query.order_by(sort_column.desc(), Supplier.name.asc())
        else:
            query = query.order_by(sort_column.asc(), Supplier.name.asc())

        count_query = select(func.count()).select_from(query.order_by(None).subquery())
        total = db.scalar(count_query) or 0
        items = list(db.scalars(query.offset((page - 1) * size).limit(size)).all())
        return items, total

    def get_by_id(self, db: Session, item_id: str) -> Supplier | None:
        return db.get(Supplier, item_id)

    def find_duplicate(self, db: Session, *, name: str, exclude_id: str | None = None) -> Supplier | None:
        query = select(Supplier).where(func.lower(Supplier.name) == name.lower())
        if exclude_id is not None:
            query = query.where(Supplier.id != exclude_id)
        return db.scalars(query).first()

    def add(self, db: Session, item: Supplier) -> Supplier:
        db.add(item)
        db.flush()
        return item

    def delete(self, db: Session, item: Supplier) -> Supplier:
        item.is_active = False
        db.add(item)
        db.flush()
        return item