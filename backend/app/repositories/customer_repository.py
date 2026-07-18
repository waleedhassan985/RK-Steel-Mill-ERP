from __future__ import annotations

from sqlalchemy import Select, func, or_, select
from sqlalchemy.orm import Session

from app.models.customer import Customer

_ALLOWED_SORT_COLUMNS = {
    'name': Customer.name,
    'mobile': Customer.mobile,
    'phone': Customer.phone,
    'created_at': Customer.created_at,
    'updated_at': Customer.updated_at,
}


class CustomerRepository:
    def build_query(self, *, search: str | None = None, status: str = 'all') -> Select[tuple[Customer]]:
        query = select(Customer)
        conditions = []

        if search:
            term = f'%{search.lower()}%'
            conditions.append(
                or_(
                    func.lower(Customer.name).like(term),
                    func.lower(Customer.mobile).like(term),
                    func.lower(func.coalesce(Customer.phone, '')).like(term),
                    func.lower(func.coalesce(Customer.address, '')).like(term),
                )
            )

        normalized_status = status.lower()
        if normalized_status == 'active':
            conditions.append(Customer.is_active.is_(True))
        elif normalized_status == 'inactive':
            conditions.append(Customer.is_active.is_(False))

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
    ) -> tuple[list[Customer], int]:
        query = self.build_query(search=search, status=status)
        sort_column = _ALLOWED_SORT_COLUMNS[sort_by]
        if sort_order.lower() == 'desc':
            query = query.order_by(sort_column.desc(), Customer.name.asc())
        else:
            query = query.order_by(sort_column.asc(), Customer.name.asc())

        count_query = select(func.count()).select_from(query.order_by(None).subquery())
        total = db.scalar(count_query) or 0
        items = list(db.scalars(query.offset((page - 1) * size).limit(size)).all())
        return items, total

    def get_by_id(self, db: Session, item_id: str) -> Customer | None:
        return db.get(Customer, item_id)

    def find_duplicate(self, db: Session, *, name: str, exclude_id: str | None = None) -> Customer | None:
        query = select(Customer).where(func.lower(Customer.name) == name.lower())
        if exclude_id is not None:
            query = query.where(Customer.id != exclude_id)
        return db.scalars(query).first()

    def add(self, db: Session, item: Customer) -> Customer:
        db.add(item)
        db.flush()
        return item

    def delete(self, db: Session, item: Customer) -> Customer:
        item.is_active = False
        db.add(item)
        db.flush()
        return item