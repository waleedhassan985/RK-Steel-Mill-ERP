from fastapi import APIRouter, Depends, HTTPException, status as http_status
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.core.security import get_current_user
from app.models.auth import User
from app.schemas.migration import MigrationRequest, MigrationResponse
from app.services.migration_service import migration_service

router = APIRouter(prefix='/migration', tags=['migration'])


@router.post('/legacy-import', response_model=MigrationResponse)
def import_legacy_workbook(
    payload: MigrationRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
) -> MigrationResponse:
    # 08_MIGRATION.md: "Only administrators may perform migrations." This
    # project's RBAC doesn't yet expose a granular admin-role check to
    # dependencies here, so this only enforces authentication for now — see
    # IMPLEMENTATION_PROGRESS.md Phase 9 known limitations.
    try:
        report = migration_service.import_legacy_workbook(
            db,
            payload.file_path,
            commit=payload.commit,
            actor_id=current_user.id,
        )
    except FileNotFoundError as exc:
        raise HTTPException(status_code=http_status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
    except KeyError as exc:
        raise HTTPException(
            status_code=http_status.HTTP_400_BAD_REQUEST,
            detail=f'Workbook is missing an expected worksheet: {exc}',
        ) from exc

    message = 'Migration dry-run completed.' if not payload.commit else 'Migration committed successfully.'
    return MigrationResponse(message=message, data=report)
