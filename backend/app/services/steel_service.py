from __future__ import annotations

from math import ceil

from fastapi import HTTPException, status as http_status
from sqlalchemy.orm import Session

from app.models.steel import SteelItem
from app.repositories.steel_repository import SteelRepository
from app.schemas.steel import SteelCreate, SteelListData, SteelPaginationMeta, SteelOut, SteelUpdate

_ALLOWED_SORT_COLUMNS = {'code', 'name', 'category', 'unit', 'legacy_sr_no', 'created_at', 'updated_at'}
_ALLOWED_STATUSES = {'all', 'active', 'inactive'}


class SteelService:
    def __init__(self, repository: SteelRepository | None = None) -> None:
        self._repository = repository or SteelRepository()

    def list_steel(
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
    ) -> SteelListData:
        self._validate_listing(page=page, size=size, status=status, sort_by=sort_by, sort_order=sort_order)
        normalized_search = self._normalize_optional(search)
        normalized_category = self._normalize_optional(category)
        items, total = self._repository.list(
            db,
            search=normalized_search,
            category=normalized_category,
            status=status.lower(),
            page=page,
            size=size,
            sort_by=sort_by,
            sort_order=sort_order,
        )
        total_pages = max(1, ceil(total / size)) if total > 0 else 0
        return SteelListData(
            items=[SteelOut.model_validate(item) for item in items],
            pagination=SteelPaginationMeta(
                total=total,
                page=page,
                size=size,
                total_pages=total_pages,
                sort_by=sort_by,
                sort_order=sort_order.lower(),
                search=normalized_search,
                category=normalized_category,
                status=status.lower(),
            ),
        )

    def get_steel(self, db: Session, item_id: str) -> SteelOut:
        item = self._repository.get_by_id(db, item_id)
        if item is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Steel item not found.')
        return SteelOut.model_validate(item)

    def create_steel(self, db: Session, payload: SteelCreate, *, actor_id: str | None = None) -> SteelOut:
        normalized = self._normalize_payload(payload)
        self._ensure_unique(db, code=normalized['code'], name=normalized['name'])
        item = SteelItem(**normalized, created_by=actor_id, updated_by=actor_id)
        self._repository.add(db, item)
        db.commit()
        db.refresh(item)
        return SteelOut.model_validate(item)

    def update_steel(self, db: Session, item_id: str, payload: SteelUpdate, *, actor_id: str | None = None) -> SteelOut:
        item = self._repository.get_by_id(db, item_id)
        if item is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Steel item not found.')

        normalized = self._normalize_payload(payload, partial=True)
        candidate_code = normalized.get('code', item.code)
        candidate_name = normalized.get('name', item.name)
        self._ensure_unique(db, code=candidate_code, name=candidate_name, exclude_id=item.id)

        for field, value in normalized.items():
            setattr(item, field, value)
        item.updated_by = actor_id
        self._repository.add(db, item)
        db.commit()
        db.refresh(item)
        return SteelOut.model_validate(item)

    def delete_steel(self, db: Session, item_id: str, *, actor_id: str | None = None) -> SteelOut:
        item = self._repository.get_by_id(db, item_id)
        if item is None:
            raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail='Steel item not found.')
        self._repository.delete(db, item)
        item.updated_by = actor_id
        db.commit()
        db.refresh(item)
        return SteelOut.model_validate(item)

    def _ensure_unique(self, db: Session, *, code: str, name: str, exclude_id: str | None = None) -> None:
        duplicate = self._repository.find_duplicate(db, code=code, name=name, exclude_id=exclude_id)
        if duplicate is None:
            return

        if duplicate.code.lower() == code.lower():
            raise HTTPException(status_code=http_status.HTTP_409_CONFLICT, detail='Steel code must be unique.')
        raise HTTPException(status_code=http_status.HTTP_409_CONFLICT, detail='Steel name must be unique.')

    def _normalize_payload(self, payload: SteelCreate | SteelUpdate, *, partial: bool = False) -> dict[str, object]:
        data = payload.model_dump(exclude_unset=partial)
        normalized: dict[str, object] = {}

        for field, value in data.items():
            if isinstance(value, str):
                normalized[field] = value.strip() if value.strip() else value
            else:
                normalized[field] = value

        if not partial or 'code' in normalized:
            normalized['code'] = self._normalize_required_text(str(normalized.get('code', '')))
        if not partial or 'name' in normalized:
            normalized['name'] = self._normalize_required_text(str(normalized.get('name', '')))
        if 'category' in normalized:
            normalized['category'] = self._normalize_optional(normalized['category'])
        if 'unit' in normalized:
            normalized['unit'] = self._normalize_optional(normalized['unit'])
        if 'description' in normalized and isinstance(normalized['description'], str):
            normalized['description'] = normalized['description'].strip() or None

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

    def _normalize_optional(self, value: object) -> str | None:
        if value is None:
            return None
        if isinstance(value, str):
            normalized = value.strip()
            return normalized or None
        return str(value)


steel_service = SteelService()
