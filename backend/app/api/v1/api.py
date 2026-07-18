from fastapi import APIRouter

from app.api.v1.auth import router as auth_router
from app.api.v1.account_ledgers import router as account_ledgers_router
from app.api.v1.accounting_reports import router as accounting_reports_router
from app.api.v1.customer import router as customer_router
from app.api.v1.health import router as health_router
from app.api.v1.inventory import engine_router as inventory_engine_router, router as inventory_router
from app.api.v1.migration import router as migration_router
from app.api.v1.reports import router as reports_router
from app.api.v1.transactions import router as transactions_router
from app.api.v1.steel import router as steel_router
from app.api.v1.supplier import router as supplier_router

api_router = APIRouter()
api_router.include_router(health_router)
api_router.include_router(auth_router)
api_router.include_router(steel_router)
api_router.include_router(customer_router)
api_router.include_router(supplier_router)
api_router.include_router(account_ledgers_router)
api_router.include_router(transactions_router)
api_router.include_router(inventory_router)
api_router.include_router(inventory_engine_router)
api_router.include_router(accounting_reports_router)
api_router.include_router(reports_router)
api_router.include_router(migration_router)