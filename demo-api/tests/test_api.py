from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_health() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "healthy"}


def test_sum() -> None:
    response = client.get("/sum?a=10&b=20")
    assert response.status_code == 200
    assert response.json() == {"result": 30}


def test_root() -> None:
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["message"] == "Enterprise API running"
