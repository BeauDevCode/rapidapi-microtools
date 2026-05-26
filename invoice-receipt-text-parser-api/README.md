# Invoice & Receipt Text Parser API

Plain-text receipt and invoice parsing for small business tools, finance automation, bookkeeping workflows, and SaaS products.

## Overview

This MVP accepts text input, not images or OCR. It uses regex and heuristics to extract vendors, dates, totals, taxes, invoice numbers, customers, line items, money values, confidence scores, and warnings. It does not claim perfect accounting accuracy.

## Why People Use It

- Turn pasted receipt text into structured JSON.
- Parse invoice fields for workflow automation.
- Normalize money strings from emails, PDFs, or OCR outputs.
- Add lightweight document extraction to small business tools.

## Endpoints

| Method | Path | Description |
| --- | --- | --- |
| GET | `/` | API overview |
| GET | `/health` | Health check |
| POST | `/parse-receipt` | Parse plain receipt text |
| POST | `/parse-invoice` | Parse plain invoice text |
| POST | `/normalize-money` | Normalize money strings and currency hints |

## Input Examples

```json
{
  "text": "ACME Market\nDate: 2026-05-01\nCoffee Beans 12.50\nSubtotal $12.50\nTax $1.00\nTotal $13.50"
}
```

```json
{
  "amounts": ["$1,234.56", "12.50", "USD 99.00"]
}
```

## Output Examples

```json
{
  "vendor": "ACME Market",
  "date": "2026-05-01",
  "currency": "USD",
  "subtotal": 12.5,
  "tax": 1.0,
  "total": 13.5,
  "line_items": [
    {
      "description": "Coffee Beans",
      "amount": 12.5
    }
  ],
  "confidence": 80,
  "warnings": []
}
```

## Curl Examples

```bash
curl -X POST http://localhost:8000/parse-invoice \
  -H "Content-Type: application/json" \
  -d '{"text":"Northwind Services\nInvoice #: INV-1009\nBill To: Contoso LLC\nConsulting 2 150.00 300.00\nAmount Due $300.00"}'
```

## Local Run Instructions

```bash
pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

Open `http://localhost:8000/docs` for OpenAPI documentation.

## Tests

```bash
pytest
```

## Docker Instructions

```bash
docker build -t invoice-receipt-text-parser-api .
docker run -p 8000:8000 invoice-receipt-text-parser-api
```

## Deployment Notes

- Render: build command `pip install -r requirements.txt`, start command `uvicorn main:app --host 0.0.0.0 --port $PORT`.
- Railway: deploy from GitHub and use `$PORT`.
- Fly.io: deploy with the included Dockerfile.

## RapidAPI Listing

- Title: Invoice & Receipt Text Parser API
- Category: Finance / Business / Document Parsing
- Tags: invoice parser, receipt parser, finance automation, bookkeeping, OCR text, expense tracking
- Short description: Parse plain receipt and invoice text into structured JSON with confidence scores and warnings.
- Long description: Invoice & Receipt Text Parser API helps small business tools and automation workflows convert receipt or invoice text into structured fields. It extracts totals, taxes, dates, vendors, customers, invoice numbers, line items, and normalized money values. OCR can be added later as a paid feature.

## Suggested Pricing

- Free: 50 requests/month
- Starter: $5/month, 1,000 requests/month
- Pro: $19/month, 20,000 requests/month
- Business: $49/month, 100,000 requests/month

Pricing can be adjusted after real usage data.

## Common Customer Use Cases

- Expense tracking workflows.
- Invoice email parsing.
- Receipt text cleanup after OCR.
- Bookkeeping SaaS prototypes.
- Finance automation integrations.

## Limitations

- Accepts text only; no image OCR in the MVP.
- Regex and heuristic extraction can miss unusual layouts.
- Confidence scores are guidance, not accounting guarantees.

## Changelog

- 1.0.0: Initial MVP with receipt parsing, invoice parsing, and money normalization endpoints.
