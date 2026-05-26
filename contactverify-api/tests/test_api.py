from fastapi.testclient import TestClient

from main import app


client = TestClient(app)


def test_health() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "contactverify-api"}


def test_root() -> None:
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["docs"] == "/docs"


def test_validate_email_valid() -> None:
    response = client.post("/validate-email", json={"email": "Jane.Doe+signup@example.com"})
    assert response.status_code == 200
    data = response.json()
    assert data["is_valid_format"] is True
    assert data["domain"] == "example.com"
    assert data["is_disposable"] is False


def test_validate_email_disposable() -> None:
    response = client.post("/validate-email", json={"email": "test@mailinator.com"})
    assert response.status_code == 200
    assert response.json()["is_disposable"] is True


def test_validate_email_empty() -> None:
    response = client.post("/validate-email", json={"email": ""})
    assert response.status_code == 422
    assert response.json()["error"] == "Validation error"


def test_validate_email_too_long() -> None:
    response = client.post("/validate-email", json={"email": "a" * 255})
    assert response.status_code == 422
    assert "254" in response.json()["details"]


def test_validate_phone_valid_us() -> None:
    response = client.post("/validate-phone", json={"phone": "(415) 555-1212", "country": "US"})
    assert response.status_code == 200
    data = response.json()
    assert data["is_possible"] is True
    assert data["normalized_e164"] == "+14155551212"


def test_validate_phone_invalid_country() -> None:
    response = client.post("/validate-phone", json={"phone": "4155551212", "country": "ZZ"})
    assert response.status_code == 422
    assert "country" in response.json()["details"]


def test_clean_contact_quality_score() -> None:
    response = client.post(
        "/clean-contact",
        json={"name": "  jane DOE ", "email": "jane@example.com", "phone": "4155551212", "country": "US"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["name"] == "Jane Doe"
    assert data["quality_score"] >= 80
    assert data["email"]["is_valid_format"] is True
    assert data["phone"]["normalized_e164"] == "+14155551212"
