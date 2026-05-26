# ContactVerify API RapidAPI Listing

## Listing Basics

- API title: ContactVerify API
- Short description: Validate and clean emails, phone numbers, and contact records for SaaS forms, CRMs, and lead tools.
- Category: Data
- Tags/search keywords: email validation, phone validation, contact validation, CRM, lead validation, data cleaning, signup forms, SaaS
- Deployed public base URL: `TODO: replace with deployed Render URL`
- Expected Render URL format: `https://contactverify-api.onrender.com`

## Long Description

ContactVerify API helps SaaS products, signup forms, CRMs, lead tools, and automation workflows clean contact data before storing or syncing it. It validates email format, flags common disposable domains, normalizes phone numbers with country-aware parsing, and returns a practical contact quality score. The API is stateless, JSON-first, and honest about limitations: format-valid email does not guarantee inbox deliverability.

## Endpoint List

| Method | Path | Description |
| --- | --- | --- |
| GET | `/health` | Health check for uptime monitoring. |
| POST | `/validate-email` | Validate email format, domain, disposable status, and normalized form. |
| POST | `/validate-phone` | Validate and normalize a phone number. |
| POST | `/clean-contact` | Clean a combined name, email, and phone record. |

## Request And Response Examples

### GET /health

Response:

```json
{
  "status": "ok",
  "service": "contactverify-api"
}
```

### POST /validate-email

Request:

```json
{
  "email": "test@example.com"
}
```

Response:

```json
{
  "email": "test@example.com",
  "is_valid_format": true,
  "domain": "example.com",
  "is_disposable": false,
  "normalized": "test@example.com",
  "warnings": ["Format is valid, but inbox deliverability is not verified."]
}
```

### POST /validate-phone

Request:

```json
{
  "phone": "(415) 555-1212",
  "country": "US"
}
```

Response:

```json
{
  "input": "(415) 555-1212",
  "is_possible": true,
  "normalized_e164": "+14155551212",
  "national_format": "(415) 555-1212",
  "country": "US",
  "warnings": []
}
```

### POST /clean-contact

Request:

```json
{
  "name": "  jane DOE  ",
  "email": "jane@example.com",
  "phone": "4155551212",
  "country": "US"
}
```

Response:

```json
{
  "name": "Jane Doe",
  "email": {
    "normalized": "jane@example.com",
    "is_valid_format": true,
    "is_disposable": false
  },
  "phone": {
    "normalized_e164": "+14155551212",
    "is_possible": true
  },
  "quality_score": 100,
  "warnings": ["Format is valid, but inbox deliverability is not verified."]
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

ContactVerify API validates contact data format and normalization signals. It does not guarantee inbox deliverability, phone ownership, consent, compliance status, or lead quality.

## Final RapidAPI Test Checklist

- Replace the base URL placeholder with the deployed Render URL.
- Test `GET /health`.
- Test `POST /validate-email`.
- Test `POST /validate-phone`.
- Test `POST /clean-contact`.
- Confirm all responses are valid JSON.
- Confirm pricing tiers are configured.
- Confirm no secrets are committed.

