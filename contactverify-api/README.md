# ContactVerify API

Email validation, disposable-domain detection, phone normalization, and contact cleanup for SaaS signup forms, CRMs, lead tools, and automation workflows.

## Overview

ContactVerify API validates contact data honestly: email format checks are not inbox deliverability checks, and phone parsing reports whether a number is possible for the selected country. The MVP is stateless and does not use paid external APIs.

## Why People Use It

- Clean signup form data before it reaches a CRM.
- Normalize phone numbers to E.164.
- Flag disposable email domains.
- Score lead/contact quality for simple automation workflows.

## Endpoints

| Method | Path | Description |
| --- | --- | --- |
| GET | `/` | API overview |
| GET | `/health` | Health check |
| POST | `/validate-email` | Validate email format and disposable domain |
| POST | `/validate-phone` | Validate and normalize phone number |
| POST | `/clean-contact` | Clean name, email, and phone together |

## Input Examples

```json
{
  "email": "Jane.Doe+signup@example.com"
}
```

```json
{
  "phone": "(415) 555-1212",
  "country": "US"
}
```

```json
{
  "name": "  jane DOE  ",
  "email": "jane@example.com",
  "phone": "4155551212",
  "country": "US"
}
```

## Output Examples

```json
{
  "email": "Jane.Doe+signup@example.com",
  "is_valid_format": true,
  "domain": "example.com",
  "is_disposable": false,
  "normalized": "Jane.Doe+signup@example.com",
  "warnings": ["Format is valid, but inbox deliverability is not verified."]
}
```

## Curl Examples

```bash
curl -X POST http://localhost:8000/clean-contact \
  -H "Content-Type: application/json" \
  -d '{"name":"Jane Doe","email":"jane@example.com","phone":"4155551212","country":"US"}'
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
docker build -t contactverify-api .
docker run -p 8000:8000 contactverify-api
```

## Deployment Notes

- Render: build command `pip install -r requirements.txt`, start command `uvicorn main:app --host 0.0.0.0 --port $PORT`.
- Railway: deploy from GitHub and use `$PORT`.
- Fly.io: deploy with the included Dockerfile.

## RapidAPI Listing

- Title: ContactVerify API
- Category: Data Validation / CRM / SaaS
- Tags: email validation, phone validation, CRM, lead enrichment, contact cleanup, disposable email
- Short description: Validate email format, flag disposable domains, normalize phone numbers, and clean contact records.
- Long description: ContactVerify API helps SaaS apps, CRMs, signup forms, and lead tools clean contact data with honest format validation, disposable-domain detection, country-aware phone normalization, and contact quality scoring. It does not claim inbox deliverability unless MX checks are added later.

## Suggested Pricing

- Free: 50 requests/month
- Starter: $5/month, 1,000 requests/month
- Pro: $19/month, 20,000 requests/month
- Business: $49/month, 100,000 requests/month

Pricing can be adjusted after real usage data.

## Common Customer Use Cases

- SaaS signup form validation.
- CRM import cleanup.
- Lead scoring workflows.
- Phone normalization for SMS tools.
- Disposable email filtering.

## Limitations

- Email validation checks format and disposable domains, not inbox deliverability.
- Phone validation reports possible/normalized numbers, not ownership.
- Disposable domain list is intentionally small for the MVP.

## Changelog

- 1.0.0: Initial MVP with email validation, phone validation, and contact cleanup endpoints.
