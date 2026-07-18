from __future__ import annotations

from math import ceil
import re

from fastapi import HTTPException, status as http_status
from sqlalchemy.orm import Session

from app.models.accounting import AccountLedger
from app.models.supplier import Supplier
from app.repositories.supplier_repository import SupplierRepository
from app.schemas.supplier import SupplierCreate, SupplierListData, SupplierOut, SupplierPaginationMeta, SupplierUpdate

_ALLOWED_SORT_COLUMNS = {'name', 'mobile', 'phone', 'created_at', 'updated_at'}
_ALLOWED_STATUSES = {'all', 'active', 'inactive'}
_MOBILE_PATTERN = re.compile(r'^[0-9+()\-\s]{7,32}$')


class SupplierService:
    def __init__(self, repository: SupplierRepository | None = None) -> None:
        self._repository = repository or SupplierRepository()

    def list_supplier(
        self,
        db: Session,
        *,
        search: str | None = None,
        status: str = 'all',
        page: int = 1,
        size: int = 10,
        sort_by: str = 'name',
        sort_order: str = 'asc',
    ) -> SupplierListData:
        self._validate_listing(page=page, size=size, status=status, sort_by=sort_by, sort_order=sort_order)
        normalized_search = self._normalize_optional(search)
        items, total = self._repository.list(
            db,
            search=normalized_search,
            status=status.lower(),
            page=page,
            size=size,
            sort_by=sort_by,
            sort_order=sort_order,
        )
        total_pages = max(1, ceil(total / size)) if total > 0 else 0
        return SupplierListData(
            items=[SupplierOut.model_validate(item) for item in items],
            pagination=SupplierPaginationMeta(
                total=total,
                page=page,
                size=size,
                total_pages=total_pages,
                sort_by=sort_by,
                sort_order=sort_order.lower(),
                search=normalized_search,
                status=status.lower(),
            ),
        )

    def get_supplier(self, db: Session, item_id: str) -> SupplierOut:
        item = self._repository.get_by_id(db, item_id)
        if item is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Supplier not found.')
        return SupplierOut.model_validate(item)

    def create_supplier(self, db: Session, payload: SupplierCreate, *, actor_id: str | None = None) -> SupplierOut:
        normalized = self._normalize_payload(payload)
        self._ensure_unique(db, name=normalized['name'])
        item = Supplier(**normalized, created_by=actor_id, updated_by=actor_id)
        self._repository.add(db, item)
        db.add(
            AccountLedger(
                name=item.name,
                category='supplier',
                address=item.address,
                phone=item.phone,
                supplier_id=item.id,
                created_by=actor_id,
                updated_by=actor_id,
            )
        )
        db.commit()
        db.refresh(item)
        return SupplierOut.model_validate(item)

    def update_supplier(self, db: Session, item_id: str, payload: SupplierUpdate, *, actor_id: str | None = None) -> SupplierOut:
        item = self._repository.get_by_id(db, item_id)
        if item is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Supplier not found.')

        normalized = self._normalize_payload(payload, partial=True)
        candidate_name = normalized.get('name', item.name)
        self._ensure_unique(db, name=candidate_name, exclude_id=item.id)

        for field, value in normalized.items():
            setattr(item, field, value)
        item.updated_by = actor_id
        self._repository.add(db, item)
        db.commit()
        db.refresh(item)
        return SupplierOut.model_validate(item)

    def delete_supplier(self, db: Session, item_id: str, *, actor_id: str | None = None) -> SupplierOut:
        item = self._repository.get_by_id(db, item_id)
        if item is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Supplier not found.')
        self._repository.delete(db, item)
        item.updated_by = actor_id
        db.commit()
        db.refresh(item)
        return SupplierOut.model_validate(item)

    def _ensure_unique(self, db: Session, *, name: str, exclude_id: str | None = None) -> None:
        duplicate = self._repository.find_duplicate(db, name=name, exclude_id=exclude_id)
        if duplicate is None:
            return
        raise HTTPException(status_code=http_status.HTTP_409_CONFLICT, detail='Supplier name must be unique.')

    def _normalize_payload(self, payload: SupplierCreate | SupplierUpdate, *, partial: bool = False) -> dict[str, object]:
        data = payload.model_dump(exclude_unset=partial)
        normalized: dict[str, object] = {}

        for field, value in data.items():
            if isinstance(value, str):
                normalized[field] = value.strip() if value.strip() else value
            else:
                normalized[field] = value

        if not partial or 'name' in normalized:
            normalized['name'] = self._normalize_required_text(str(normalized.get('name', '')))
        if 'mobile' in normalized or not partial:
            mobile = str(normalized.get('mobile', ''))
            normalized['mobile'] = self._normalize_mobile(mobile)
        if 'phone' in normalized:
            normalized['phone'] = self._normalize_optional(normalized['phone'])
        if 'address' in normalized and isinstance(normalized['address'], str):
            normalized['address'] = normalized['address'].strip() or None

        return normalized

    def _validate_listing(self, *, page: int, size: int, status: str, sort_by: str, sort_order: str) -> None:
        if page < 1:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Page must be at least 1.')
        if size < 1 or size > 100:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Size must be between 1 and 100.')
        if status.lower() not in _ALLOWED_STATUSES:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Invalid status filter.')
        if sort_by not in _ALLOWED_SORT_COLUMNS:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Invalid sort field.')
        if sort_order.lower() not in {'asc', 'desc'}:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Invalid sort order.')

    def _normalize_required_text(self, value: str) -> str:
        normalized = value.strip()
        if not normalized:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Required text fields cannot be blank.')
        return normalized

    def _normalize_mobile(self, value: str) -> str:
        normalized = value.strip()
        if not normalized:
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Mobile number cannot be blank.')
        if not _MOBILE_PATTERN.fullmatch(normalized):
            raise HTTPException(status_code=http_status.HTTP_400_BAD_REQUEST, detail='Invalid mobile number format.')
        return normalized

    def _normalize_optional(self, value: object) -> str | None:
        if value is None:
            return None
        if isinstance(value, str):
            normalized = value.strip()
            return normalized or None
        return str(value)


supplier_service = SupplierService()