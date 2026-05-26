# Project Status: Invoice & Receipt Text Parser API

## Built

- FastAPI app with OpenAPI docs.
- CORS middleware.
- Pydantic models and validation.
- Clean JSON validation errors.
- Input length limits and empty input handling.
- Receipt parsing for vendor, date, currency, subtotal, tax, total, and line items.
- Invoice parsing for invoice number, vendor, customer, dates, totals, and line items.
- Money normalization endpoint.
- Confidence scoring and warnings.
- Dockerfile, requirements, README, and `.env.example`.
- Pytest coverage for health, valid receipt/invoice parsing, empty input, long input, money normalization, and invalid amount arrays.

## How To Test

```bash
pip install -r requirements.txt
pytest
uvicorn main:app --host 0.0.0.0 --port 8000
```

## Docker

```bash
docker build -t invoice-receipt-text-parser-api .
docker run -p 8000:8000 invoice-receipt-text-parser-api
```

## Notes

- No paid APIs, OCR engines, or model keys are required.
- The API is stateless and suitable for RapidAPI deployment.
