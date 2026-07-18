# RK Steel Mill ERP

Phase 1 foundation for the legacy Excel/VBA replacement.

## Stack

- Flutter Desktop
- Riverpod
- Go Router
- FastAPI
- SQLAlchemy 2
- Alembic
- PostgreSQL
- Docker and Docker Compose

## Repository Layout

- `frontend/` Flutter desktop application
- `backend/` FastAPI service and Alembic migration scaffolding
- `docker/` Container build files
- `Docs/` Reverse-engineering and implementation documentation

## Local Development

### Frontend

```bash
cd frontend
flutter pub get
flutter test
flutter run -d macos --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```

### Backend

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

### Docker

```bash
cp .env.example .env
docker compose up --build postgres backend
```

## Notes

- Business modules are intentionally not implemented in Phase 1.
- The Flutter app is a desktop foundation only.
- The backend currently exposes health endpoints and migration scaffolding only.