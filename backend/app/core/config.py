from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = 'RK Steel Mill ERP API'
    app_version: str = '0.1.0'
    api_v1_prefix: str = '/api/v1'
    database_url: str = 'postgresql+psycopg://steel_erp:steel_erp@postgres:5432/steel_erp'
    cors_origins: str = 'http://localhost:3000,http://localhost:5173'
    jwt_secret_key: str = 'change-me-in-env'
    jwt_algorithm: str = 'HS256'
    access_token_expire_minutes: int = 30
    refresh_token_expire_days: int = 7
    bootstrap_admin_enabled: bool = True
    bootstrap_admin_username: str = 'admin'
    bootstrap_admin_password: str = 'admin123'

    model_config = SettingsConfigDict(
        env_file='.env',
        env_file_encoding='utf-8',
        extra='ignore',
    )

    @property
    def cors_origin_list(self) -> list[str]:
        return [
            origin.strip()
            for origin in self.cors_origins.split(',')
            if origin.strip()
        ]


@lru_cache
def get_settings() -> Settings:
    return Settings()