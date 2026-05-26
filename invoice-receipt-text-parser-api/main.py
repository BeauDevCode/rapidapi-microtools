import re
from datetime import datetime
from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator


SERVICE_NAME = "invoice-receipt-text-parser-api"
MAX_TEXT_LENGTH = 20000
MAX_AMOUNTS = 100
MAX_AMOUNT_LENGTH = 80
CURRENCY_SYMBOLS = {"$": "USD", "€": "EUR", "£": "GBP", "¥": "JPY"}
CURRENCY_CODES = {"USD", "EUR", "GBP", "CAD", "AUD", "JPY", "INR", "MXN"}


def validate_text(value: str, field_name: str = "text") -> str:
    if value is None or not value.strip():
        raise ValueError(f"{field_name} must not be empty")
    if len(value) > MAX_TEXT_LENGTH:
        raise ValueError(f"{field_name} must be {MAX_TEXT_LENGTH} characters or fewer")
    return value.strip()


def parse_money(value: str) -> tuple[float | None, str | None]:
    cleaned = value.strip()
    currency = None
    for symbol, code in CURRENCY_SYMBOLS.items():
        if symbol in cleaned:
            currency = code
            break
    for code in CURRENCY_CODES:
        if re.search(rf"\b{code}\b", cleaned, re.IGNORECASE):
            currency = code
            break
    match = re.search(r"-?\d[\d,]*(?:\.\d{1,2})?", cleaned)
    if not match:
        return None, currency
    amount = float(match.group(0).replace(",", ""))
    return round(amount, 2), currency


def find_labeled_amount(text: str, labels: list[str]) -> tuple[float, str | None]:
    for label in labels:
        pattern = rf"\b{re.escape(label)}\b\s*[:\-]?\s*([A-Z]{{3}}\s*)?([$€£¥]?\s*-?\d[\d,]*(?:\.\d{{1,2}})?)"
        match = re.search(pattern, text, flags=re.IGNORECASE)
        if match:
            amount, currency = parse_money(" ".join(part for part in match.groups() if part))
            return amount or 0.0, currency
    return 0.0, None


def find_date(text: str, labels: list[str] | None = None) -> str | None:
    search_text = text
    if labels:
        for label in labels:
            match = re.search(rf"{label}\s*[:\-]?\s*([A-Za-z]{{3,9}}\s+\d{{1,2}},?\s+\d{{4}}|\d{{1,2}}[/-]\d{{1,2}}[/-]\d{{2,4}}|\d{{4}}-\d{{2}}-\d{{2}})", text, flags=re.IGNORECASE)
            if match:
                search_text = match.group(1)
                break
    match = re.search(r"\b([A-Za-z]{3,9}\s+\d{1,2},?\s+\d{4}|\d{1,2}[/-]\d{1,2}[/-]\d{2,4}|\d{4}-\d{2}-\d{2})\b", search_text)
    if not match:
        return None
    raw = match.group(1)
    for fmt in ("%Y-%m-%d", "%m/%d/%Y", "%m/%d/%y", "%m-%d-%Y", "%m-%d-%y", "%B %d, %Y", "%B %d %Y", "%b %d, %Y", "%b %d %Y"):
        try:
            return datetime.strptime(raw, fmt).date().isoformat()
        except ValueError:
            continue
    return raw


def find_vendor(lines: list[str]) -> str | None:
    for line in lines[:5]:
        stripped = line.strip()
        if stripped and not re.search(r"invoice|receipt|date|total|subtotal|tax", stripped, flags=re.IGNORECASE):
            return stripped[:120]
    return None


def find_invoice_number(text: str) -> str | None:
    match = re.search(r"\b(?:invoice|inv)\s*(?:number|no\.?|#)?\s*[:#-]?\s*([A-Za-z0-9-]{3,})", text, flags=re.IGNORECASE)
    return match.group(1) if match else None


def find_customer(text: str) -> str | None:
    match = re.search(r"(?:bill to|customer|client)\s*[:\-]\s*(.+)", text, flags=re.IGNORECASE)
    return match.group(1).strip()[:120] if match else None


def find_currency(text: str, amounts: list[float]) -> str | None:
    for symbol, code in CURRENCY_SYMBOLS.items():
        if symbol in text:
            return code
    for code in CURRENCY_CODES:
        if re.search(rf"\b{code}\b", text, re.IGNORECASE):
            return code
    return "USD" if amounts and "$" in text else None


def parse_receipt_line_items(lines: list[str]) -> list[dict[str, Any]]:
    items = []
    for line in lines:
        if re.search(r"subtotal|total|tax|change|cash|card|visa|mastercard", line, flags=re.IGNORECASE):
            continue
        match = re.search(r"(.+?)\s+([$€£¥]?\d[\d,]*(?:\.\d{2}))\s*$", line.strip())
        if match:
            amount, _ = parse_money(match.group(2))
            description = re.sub(r"\s+", " ", match.group(1)).strip(" -")
            if description and amount is not None:
                items.append({"description": description[:160], "amount": amount})
    return items[:30]


def parse_invoice_line_items(lines: list[str]) -> list[dict[str, Any]]:
    items = []
    for line in lines:
        if re.search(r"invoice|subtotal|total|tax|due|date|bill to|customer", line, flags=re.IGNORECASE):
            continue
        match = re.search(r"(.+?)\s+(\d+(?:\.\d+)?)\s+([$€£¥]?\d[\d,]*(?:\.\d{2}))\s+([$€£¥]?\d[\d,]*(?:\.\d{2}))\s*$", line.strip())
        if match:
            description, quantity_raw, unit_raw, amount_raw = match.groups()
            unit_price, _ = parse_money(unit_raw)
            amount, _ = parse_money(amount_raw)
            items.append(
                {
                    "description": re.sub(r"\s+", " ", description).strip(" -")[:160],
                    "quantity": float(quantity_raw),
                    "unit_price": unit_price or 0.0,
                    "amount": amount or 0.0,
                }
            )
            continue
        receipt_match = re.search(r"(.+?)\s+([$€£¥]?\d[\d,]*(?:\.\d{2}))\s*$", line.strip())
        if receipt_match:
            amount, _ = parse_money(receipt_match.group(2))
            items.append(
                {
                    "description": re.sub(r"\s+", " ", receipt_match.group(1)).strip(" -")[:160],
                    "quantity": 1.0,
                    "unit_price": amount or 0.0,
                    "amount": amount or 0.0,
                }
            )
    return items[:30]


def confidence_score(fields: list[Any], line_items: list[Any], warnings: list[str]) -> int:
    score = sum(12 for field in fields if field not in (None, "", 0, 0.0))
    if line_items:
        score += 20
    score -= len(warnings) * 5
    return max(0, min(100, score))


class TextRequest(BaseModel):
    text: str = Field(..., examples=["ACME Store\nDate: 2026-05-01\nSubtotal $10.00\nTax $0.80\nTotal $10.80"])

    @field_validator("text")
    @classmethod
    def text_is_valid(cls, value: str) -> str:
        return validate_text(value)


class LineItemReceipt(BaseModel):
    description: str
    amount: float


class ParseReceiptResponse(BaseModel):
    vendor: str | None
    date: str | None
    currency: str | None
    subtotal: float
    tax: float
    total: float
    line_items: list[LineItemReceipt]
    confidence: int
    warnings: list[str]


class LineItemInvoice(BaseModel):
    description: str
    quantity: float
    unit_price: float
    amount: float


class ParseInvoiceResponse(BaseModel):
    invoice_number: str | None
    vendor: str | None
    customer: str | None
    date: str | None
    due_date: str | None
    subtotal: float
    tax: float
    total: float
    line_items: list[LineItemInvoice]
    confidence: int
    warnings: list[str]


class NormalizeMoneyRequest(BaseModel):
    amounts: list[str] = Field(..., examples=[["$1,234.56", "12.50", "USD 99.00"]])

    @field_validator("amounts")
    @classmethod
    def amounts_are_valid(cls, value: list[str]) -> list[str]:
        if not value:
            raise ValueError("amounts must not be empty")
        if len(value) > MAX_AMOUNTS:
            raise ValueError(f"amounts must contain {MAX_AMOUNTS} values or fewer")
        cleaned = []
        for amount in value:
            if amount is None or not amount.strip():
                raise ValueError("amounts must not contain empty values")
            if len(amount) > MAX_AMOUNT_LENGTH:
                raise ValueError(f"each amount must be {MAX_AMOUNT_LENGTH} characters or fewer")
            cleaned.append(amount.strip())
        return cleaned


class NormalizedMoney(BaseModel):
    input: str
    amount: float
    currency: str | None


class NormalizeMoneyResponse(BaseModel):
    normalized: list[NormalizedMoney]


app = FastAPI(
    title="Invoice & Receipt Text Parser API",
    description="Parse plain-text receipts and invoices into structured fields using regex and heuristics.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(_: Any, exc: RequestValidationError) -> JSONResponse:
    return JSONResponse(
        status_code=422,
        content={"error": "Validation error", "details": "; ".join(str(error["msg"]) for error in exc.errors())},
    )


@app.exception_handler(HTTPException)
async def http_exception_handler(_: Any, exc: HTTPException) -> JSONResponse:
    return JSONResponse(status_code=exc.status_code, content={"error": "Request error", "details": str(exc.detail)})


@app.get("/", tags=["General"], summary="API overview")
def root() -> dict[str, str]:
    return {
        "service": SERVICE_NAME,
        "message": "Parse receipt and invoice text into structured JSON.",
        "docs": "/docs",
    }


@app.get("/health", tags=["General"], summary="Health check")
def health() -> dict[str, str]:
    return {"status": "ok", "service": SERVICE_NAME}


@app.post("/parse-receipt", response_model=ParseReceiptResponse, tags=["Document Parsing"], summary="Parse plain receipt text")
def parse_receipt(request: TextRequest) -> ParseReceiptResponse:
    lines = [line.strip() for line in request.text.splitlines() if line.strip()]
    subtotal, subtotal_currency = find_labeled_amount(request.text, ["subtotal", "sub total"])
    tax, tax_currency = find_labeled_amount(request.text, ["tax", "sales tax", "vat"])
    total, total_currency = find_labeled_amount(request.text, ["grand total", "amount due", "total"])
    line_items = parse_receipt_line_items(lines)
    warnings = []
    if not total:
        warnings.append("Total amount was not confidently detected.")
    if not line_items:
        warnings.append("No line items were confidently detected.")
    date = find_date(request.text, ["date", "purchased"])
    vendor = find_vendor(lines)
    currency = total_currency or subtotal_currency or tax_currency or find_currency(request.text, [subtotal, tax, total])
    return ParseReceiptResponse(
        vendor=vendor,
        date=date,
        currency=currency,
        subtotal=subtotal,
        tax=tax,
        total=total,
        line_items=line_items,
        confidence=confidence_score([vendor, date, subtotal, tax, total], line_items, warnings),
        warnings=warnings,
    )


@app.post("/parse-invoice", response_model=ParseInvoiceResponse, tags=["Document Parsing"], summary="Parse plain invoice text")
def parse_invoice(request: TextRequest) -> ParseInvoiceResponse:
    lines = [line.strip() for line in request.text.splitlines() if line.strip()]
    subtotal, _ = find_labeled_amount(request.text, ["subtotal", "sub total"])
    tax, _ = find_labeled_amount(request.text, ["tax", "vat"])
    total, _ = find_labeled_amount(request.text, ["amount due", "balance due", "total"])
    line_items = parse_invoice_line_items(lines)
    invoice_number = find_invoice_number(request.text)
    vendor = find_vendor(lines)
    customer = find_customer(request.text)
    date = find_date(request.text, ["invoice date", "date"])
    due_date = find_date(request.text, ["due date", "payment due"])
    warnings = []
    if not invoice_number:
        warnings.append("Invoice number was not detected.")
    if not total:
        warnings.append("Total amount was not confidently detected.")
    if not line_items:
        warnings.append("No line items were confidently detected.")
    return ParseInvoiceResponse(
        invoice_number=invoice_number,
        vendor=vendor,
        customer=customer,
        date=date,
        due_date=due_date,
        subtotal=subtotal,
        tax=tax,
        total=total,
        line_items=line_items,
        confidence=confidence_score([invoice_number, vendor, customer, date, due_date, subtotal, tax, total], line_items, warnings),
        warnings=warnings,
    )


@app.post("/normalize-money", response_model=NormalizeMoneyResponse, tags=["Document Parsing"], summary="Normalize money strings")
def normalize_money(request: NormalizeMoneyRequest) -> NormalizeMoneyResponse:
    normalized = []
    for raw in request.amounts:
        amount, currency = parse_money(raw)
        normalized.append(NormalizedMoney(input=raw, amount=amount or 0.0, currency=currency))
    return NormalizeMoneyResponse(normalized=normalized)
