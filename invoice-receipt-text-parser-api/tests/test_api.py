from fastapi.testclient import TestClient

from main import app


client = TestClient(app)


RECEIPT_TEXT = """ACME Market
Date: 2026-05-01
Coffee Beans 12.50
Notebook $4.00
Subtotal $16.50
Tax $1.32
Total $17.82
"""

INVOICE_TEXT = """Northwind Services
Invoice #: INV-1009
Invoice Date: 2026-05-03
Due Date: 2026-06-03
Bill To: Contoso LLC
Consulting Services 2 150.00 300.00
Hosting 1 $50.00 $50.00
Subtotal $350.00
Tax $28.00
Amount Due $378.00
"""


def test_health() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "invoice-receipt-text-parser-api"}


def test_root() -> None:
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["docs"] == "/docs"


def test_parse_receipt_valid() -> None:
    response = client.post("/parse-receipt", json={"text": RECEIPT_TEXT})
    assert response.status_code == 200
    data = response.json()
    assert data["vendor"] == "ACME Market"
    assert data["date"] == "2026-05-01"
    assert data["total"] == 17.82
    assert len(data["line_items"]) == 2
    assert data["confidence"] >= 70


def test_parse_invoice_valid() -> None:
    response = client.post("/parse-invoice", json={"text": INVOICE_TEXT})
    assert response.status_code == 200
    data = response.json()
    assert data["invoice_number"] == "INV-1009"
    assert data["customer"] == "Contoso LLC"
    assert data["due_date"] == "2026-06-03"
    assert data["total"] == 378.0
    assert len(data["line_items"]) >= 2


def test_normalize_money() -> None:
    response = client.post("/normalize-money", json={"amounts": ["$1,234.56", "12.50", "USD 99.00"]})
    assert response.status_code == 200
    data = response.json()["normalized"]
    assert data[0]["amount"] == 1234.56
    assert data[0]["currency"] == "USD"
    assert data[2]["currency"] == "USD"


def test_empty_input() -> None:
    response = client.post("/parse-receipt", json={"text": ""})
    assert response.status_code == 422
    assert response.json()["error"] == "Validation error"


def test_too_long_input() -> None:
    response = client.post("/parse-invoice", json={"text": "x" * 20001})
    assert response.status_code == 422
    assert "20000" in response.json()["details"]


def test_empty_amounts() -> None:
    response = client.post("/normalize-money", json={"amounts": []})
    assert response.status_code == 422
    assert "amounts" in response.json()["details"]
