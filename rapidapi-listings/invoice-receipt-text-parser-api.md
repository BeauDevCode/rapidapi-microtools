# Invoice & Receipt Text Parser API RapidAPI Listing

## Listing Basics

- API title: Invoice & Receipt Text Parser API
- Short description: Parse plain-text invoices and receipts into structured JSON for automation workflows.
- Category: Business
- Tags/search keywords: invoice parser, receipt parser, expenses, accounting automation, document parsing, finance, text extraction
- Deployed public base URL: `TODO: replace with deployed Render URL`
- Expected Render URL format: `https://invoice-receipt-text-parser-api.onrender.com`

## Long Description

Invoice & Receipt Text Parser API helps small business tools and automation workflows turn plain receipt or invoice text into structured JSON. It detects common fields such as vendor, invoice number, dates, subtotal, tax, total, and line items using regex and heuristics. This MVP accepts text input only and does not perform OCR. Confidence scores and warnings are included because accounting extraction should be reviewed before financial use.

## Endpoint List

| Method | Path | Description |
| --- | --- | --- |
| GET | `/health` | Health check for uptime monitoring. |
| POST | `/parse-receipt` | Parse receipt text into structured fields. |
| POST | `/parse-invoice` | Parse invoice text into structured fields. |
| POST | `/normalize-money` | Normalize money strings. |

## Request And Response Examples

### GET /health

Response:

```json
{
  "status": "ok",
  "service": "invoice-receipt-text-parser-api"
}
```

### POST /parse-receipt

Request:

```json
{
  "text": "ACME Store\nDate: 2026-05-01\nCoffee $4.50\nBagel $3.25\nSubtotal $7.75\nTax $0.62\nTotal $8.37"
}
```

Response:

```json
{
  "vendor": "ACME Store",
  "date": "2026-05-01",
  "currency": "USD",
  "subtotal": 7.75,
  "tax": 0.62,
  "total": 8.37,
  "line_items": [
    {
      "description": "Coffee",
      "amount": 4.5
    },
    {
      "description": "Bagel",
      "amount": 3.25
    }
  ],
  "confidence": 80,
  "warnings": []
}
```

### POST /parse-invoice

Request:

```json
{
  "text": "Acme Consulting\nInvoice # INV-1001\nBill To: Globex\nDate: 2026-05-01\nDue Date: 2026-05-15\nDesign Work 2 75.00 150.00\nSubtotal 150.00\nTax 12.00\nTotal 162.00"
}
```

Response:

```json
{
  "invoice_number": "INV-1001",
  "vendor": "Acme Consulting",
  "customer": "Globex",
  "date": "2026-05-01",
  "due_date": "2026-05-15",
  "subtotal": 150.0,
  "tax": 12.0,
  "total": 162.0,
  "line_items": [
    {
      "description": "Design Work",
      "quantity": 2.0,
      "unit_price": 75.0,
      "amount": 150.0
    }
  ],
  "confidence": 100,
  "warnings": []
}
```

### POST /normalize-money

Request:

```json
{
  "amounts": ["$1,234.56", "12.50", "USD 99.00"]
}
```

Response:

```json
{
  "normalized": [
    {
      "input": "$1,234.56",
      "amount": 1234.56,
      "currency": "USD"
    },
    {
      "input": "12.50",
      "amount": 12.5,
      "currency": null
    },
    {
      "input": "USD 99.00",
      "amount": 99.0,
      "currency": "USD"
    }
  ]
}
```

## Pricing Plan

| Plan | Price | Requests |
| --- | --- | --- |
| Free | `$0/month` | 50 requests/month |
| Starter | `$5/month` | 1,000 requests/month |
| Pro | `$19/month` | 20,000 requests/month |
| Business | `$49/month` | 100,000 requests/month |

## Limitations And Disclaimer

Invoice & Receipt Text Parser API parses plain text only. It does not perform OCR, guarantee accounting accuracy, verify vendors, or replace financial review.

## Final RapidAPI Test Checklist

- Replace the base URL placeholder with the deployed Render URL.
- Test `GET /health`.
- Test `POST /parse-receipt`.
- Test `POST /parse-invoice`.
- Test `POST /normalize-money`.
- Confirm all responses are valid JSON.
- Confirm pricing tiers are configured.
- Confirm no secrets are committed.

