import pytest
from fastapi.testclient import TestClient

from app.core.config import Settings, get_settings
from app.main import create_app

LOCAL_ORIGINS = "http://localhost:3000,http://127.0.0.1:3000"


@pytest.fixture
def client(monkeypatch):
    # Pin CORS settings so tests do not depend on a developer's local .env file.
    monkeypatch.setenv("CORS_ORIGINS", LOCAL_ORIGINS)
    get_settings.cache_clear()
    yield TestClient(create_app())
    get_settings.cache_clear()


def test_health_returns_ok(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "documind-api"}


def test_cors_allows_local_next_origins(client):
    for origin in ("http://localhost:3000", "http://127.0.0.1:3000"):
        response = client.get("/health", headers={"Origin": origin})
        assert response.headers["access-control-allow-origin"] == origin


def test_cors_rejects_unknown_origin(client):
    response = client.get("/health", headers={"Origin": "http://evil.example"})
    assert "access-control-allow-origin" not in response.headers


def test_cors_origins_are_configurable(monkeypatch):
    monkeypatch.delenv("CORS_ORIGINS", raising=False)
    settings = Settings(cors_origins="http://a.test, http://b.test ,")
    assert settings.cors_origin_list == ["http://a.test", "http://b.test"]


def test_env_file_with_bom_and_crlf_is_read(tmp_path, monkeypatch):
    # Windows editors / PowerShell 5.1 can save .env files with a BOM and CRLF line endings.
    monkeypatch.delenv("CORS_ORIGINS", raising=False)
    env_file = tmp_path / ".env"
    env_file.write_bytes(b"\xef\xbb\xbfCORS_ORIGINS=http://a.test,http://b.test\r\n")
    settings = Settings(_env_file=env_file)
    assert settings.cors_origin_list == ["http://a.test", "http://b.test"]
