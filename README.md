# RapidAPI Microtools

RapidAPI Microtools is a monorepo of five independent FastAPI MVPs built for developer tools, SaaS products, websites, AI apps, job tools, CRMs, and automation workflows. Built and maintained by BeauDevCode, each API lives in its own folder, runs independently, exposes OpenAPI docs through FastAPI, and is ready to deploy as a separate web service.

These APIs are practical MVPs: stateless, JSON-first, documented, tested, Docker-ready, and designed for RapidAPI listings without paid external API dependencies.

## APIs

| API | Folder | What it does |
| --- | --- | --- |
| Resume Job Match API | `resume-job-match-api` | Extracts skills, compares resume text to job descriptions, and suggests safe resume bullet improvements. |
| PromptShield AI Safety API | `promptshield-ai-safety-api` | Detects prompt-injection signals, redacts common PII, and estimates prompt risk before LLM calls. |
| ContactVerify API | `contactverify-api` | Validates email format, flags disposable domains, normalizes phone numbers, and cleans contact records. |
| SEO Content Intelligence API | `seo-content-intelligence-api` | Extracts keywords, analyzes basic SEO/readability signals, and generates meta suggestions. |
| Invoice & Receipt Text Parser API | `invoice-receipt-text-parser-api` | Parses plain-text receipts and invoices into structured JSON and normalizes money values. |

## Endpoint Summary

### Resume Job Match API

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/` | Service overview. |
| GET | `/health` | Health check. |
| POST | `/extract-skills` | Extract skills, keywords, roles, and tools from text. |
| POST | `/match-resume` | Compare resume text against a job description. |
| POST | `/rewrite-bullets` | Suggest safe resume bullet rewrites for a target role. |

### PromptShield AI Safety API

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/` | Service overview. |
| GET | `/health` | Health check. |
| POST | `/detect-prompt-injection` | Detect prompt-injection and jailbreak-like patterns. |
| POST | `/redact-pii` | Redact common PII and secret-like strings. |
| POST | `/analyze-prompt` | Return combined prompt risk, PII signals, token estimate, and recommendation. |

### ContactVerify API

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/` | Service overview. |
| GET | `/health` | Health check. |
| POST | `/validate-email` | Validate email format and disposable-domain status. |
| POST | `/validate-phone` | Parse, validate, and normalize a phone number. |
| POST | `/clean-contact` | Clean a combined name, email, and phone contact record. |

### SEO Content Intelligence API

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/` | Service overview. |
| GET | `/health` | Health check. |
| POST | `/extract-keywords` | Extract keywords, phrases, and word count. |
| POST | `/analyze-content` | Analyze title length, readability, keywords, issues, and recommendations. |
| POST | `/generate-meta` | Generate title options, meta description, slug, and keywords. |

### Invoice & Receipt Text Parser API

| Method | Path | Purpose |
| --- | --- | --- |
| GET | `/` | Service overview. |
| GET | `/health` | Health check. |
| POST | `/parse-receipt` | Parse receipt text into vendor, date, totals, tax, and line items. |
| POST | `/parse-invoice` | Parse invoice text into invoice number, parties, dates, totals, and line items. |
| POST | `/normalize-money` | Normalize money strings into amount and currency fields. |

## Run Locally

Each API is run from its own folder:

```bash
cd contactverify-api
python -m pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

Open:

- API docs: `http://localhost:8000/docs`
- OpenAPI JSON: `http://localhost:8000/openapi.json`
- Health check: `http://localhost:8000/health`

## Test Locally

Run tests for a single API:

```bash
cd contactverify-api
python -m pip install -r requirements.txt
pytest
```

Run tests for every API from the repo root:

```bash
for dir in resume-job-match-api promptshield-ai-safety-api contactverify-api seo-content-intelligence-api invoice-receipt-text-parser-api; do
  (cd "$dir" && python -m pip install -r requirements.txt && pytest)
done
```

On Windows PowerShell:

```powershell
$apis = @(
  "resume-job-match-api",
  "promptshield-ai-safety-api",
  "contactverify-api",
  "seo-content-intelligence-api",
  "invoice-receipt-text-parser-api"
)
foreach ($api in $apis) {
  Push-Location $api
  python -m pip install -r requirements.txt
  pytest
  Pop-Location
}
```

## Docker

Each folder includes its own Dockerfile:

```bash
cd contactverify-api
docker build -t contactverify-api .
docker run -p 8000:8000 contactverify-api
```

## Render Deployment

Deploy each API as a separate Render web service from this same GitHub repository.

Use these settings for every service:

- Environment: Python
- Build command: `pip install -r requirements.txt`
- Start command: `uvicorn main:app --host 0.0.0.0 --port $PORT`
- Health check path: `/health`

Set the Render root directory to the API folder you are deploying, such as `contactverify-api`.

Detailed Render settings for all five APIs are in [RENDER_DEPLOYMENT.md](./RENDER_DEPLOYMENT.md).

The repo also includes [render.yaml](./render.yaml) as a Render blueprint for creating all five web services from one repository.

Current deployment readiness is tracked in [DEPLOYMENT_STATUS.md](./DEPLOYMENT_STATUS.md).

## RapidAPI Publishing Checklist

For each API listing:

1. Deploy the API as its own public web service.
2. Copy the deployed base URL.
3. Create a new RapidAPI provider listing.
4. Paste the API title, short description, long description, category, and tags.
5. Add each endpoint path and method.
6. Add request and response examples from [RAPIDAPI_ALL_5_PUBLISHING.md](./RAPIDAPI_ALL_5_PUBLISHING.md).
7. Configure pricing tiers.
8. Test every endpoint through RapidAPI before publishing.

Per-listing copy files are available in [rapidapi-listings](./rapidapi-listings/). Replace each base URL placeholder after deploying the matching Render service.

Recommended publishing order:

1. ContactVerify API
2. PromptShield AI Safety API
3. Resume Job Match API
4. Invoice & Receipt Text Parser API
5. SEO Content Intelligence API

## Suggested Pricing

Pricing can be adjusted after real usage data:

| Tier | Price | Included requests |
| --- | --- | --- |
| Free | `$0/month` | 50 requests/month |
| Starter | `$5/month` | 1,000 requests/month |
| Pro | `$19/month` | 20,000 requests/month |
| Business | `$49/month` | 100,000 requests/month |

## Repository Layout

```text
rapidapi-microtools/
  .github/workflows/tests.yml
  contactverify-api/
  DEPLOYMENT_STATUS.md
  invoice-receipt-text-parser-api/
  promptshield-ai-safety-api/
  resume-job-match-api/
  seo-content-intelligence-api/
  RAPIDAPI_PUBLISHING.md
  RAPIDAPI_ALL_5_PUBLISHING.md
  rapidapi-listings/
  RENDER_DEPLOYMENT.md
  render.yaml
  README.md
```

## Limitations

These are MVP APIs built for helpful automation and developer workflows. They do not guarantee legal, hiring, accounting, SEO, cybersecurity, privacy, or compliance outcomes. Outputs should be treated as structured guidance or preprocessing signals, not final professional advice.

The MVPs do not use paid AI models, do not perform inbox deliverability verification, do not perform OCR, do not guarantee search rankings, and do not make hiring decisions.
