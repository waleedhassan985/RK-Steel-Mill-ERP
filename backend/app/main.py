from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.api import api_router
from app.core.config import get_settings
from app.db.session import Base, SessionLocal, engine
from app.models import auth as auth_models  # noqa: F401
from app.models import accounting as accounting_models  # noqa: F401
from app.models import customer as customer_models  # noqa: F401
from app.models import steel as steel_models  # noqa: F401
from app.models import supplier as supplier_models  # noqa: F401
from app.services.auth_service import seed_initial_auth_data


def create_app(init_db: bool = True) -> FastAPI:
    settings = get_settings()
    app = FastAPI(
        title=settings.app_name,
        version=settings.app_version,
        docs_url='/docs',
        redoc_url='/redoc',
    )

    # if settings.cors_origin_list:
    #     app.add_middleware(
    #         CORSMiddleware,
    #         allow_origins=settings.cors_origin_list,
    #         allow_credentials=True,
    #         allow_methods=['*'],
    #         allow_headers=['*'],
    #     )
    if 'localhost' in settings.database_url:
    # Development mode: allow all localhost origins
        app.add_middleware(
            CORSMiddleware,
            allow_origins=['http://localhost', 'http://127.0.0.1'],
            allow_credentials=True,
            allow_methods=['*'],
            allow_headers=['*'],
            allow_origin_regex=r'http://localhost:\d+',
        )
    else:
        # Production mode: use configured origins
        app.add_middleware(
            CORSMiddleware,
            allow_origins=settings.cors_origin_list,
            allow_credentials=True,
            allow_methods=['*'],
            allow_headers=['*'],
        )

    app.include_router(api_router, prefix=settings.api_v1_prefix)

    @app.get('/', tags=['health'])
    async def root() -> dict[str, str]:
        return {'status': 'ok', 'service': settings.app_name}

    if init_db:
        @app.on_event('startup')
        def _startup() -> None:
            Base.metadata.create_all(bind=engine)
            if settings.bootstrap_admin_enabled:
                with SessionLocal() as db:
                    seed_initial_auth_data(db)

    return app


app = create_app()