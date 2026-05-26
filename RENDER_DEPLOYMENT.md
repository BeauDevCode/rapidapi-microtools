# Render Deployment Guide

Deploy each API as a separate Render web service from the same GitHub repository: `BeauDevCode/rapidapi-microtools`.

Use the Python runtime for each service.

Shared settings:

- Build command: `pip install -r requirements.txt`
- Start command: `uvicorn main:app --host 0.0.0.0 --port $PORT`
- Health check path: `/health`
- Docs path after deploy: `/docs`
- OpenAPI path after deploy: `/openapi.json`

## Services

| API | Render service name | Root directory | Health check URL | Expected public URL format |
| --- | --- | --- | --- | --- |
| ContactVerify API | `contactverify-api` | `contactverify-api` | `https://contactverify-api.onrender.com/health` | `https://contactverify-api.onrender.com` |
| PromptShield AI Safety API | `promptshield-ai-safety-api` | `promptshield-ai-safety-api` | `https://promptshield-ai-safety-api.onrender.com/health` | `https://promptshield-ai-safety-api.onrender.com` |
| Resume Job Match API | `resume-job-match-api` | `resume-job-match-api` | `https://resume-job-match-api.onrender.com/health` | `https://resume-job-match-api.onrender.com` |
| Invoice & Receipt Text Parser API | `invoice-receipt-text-parser-api` | `invoice-receipt-text-parser-api` | `https://invoice-receipt-text-parser-api.onrender.com/health` | `https://invoice-receipt-text-parser-api.onrender.com` |
| SEO Content Intelligence API | `seo-content-intelligence-api` | `seo-content-intelligence-api` | `https://seo-content-intelligence-api.onrender.com/health` | `https://seo-content-intelligence-api.onrender.com` |

## Manual Render Steps

1. Push this repository to GitHub.
2. In Render, choose **New Web Service**.
3. Connect the GitHub repository `BeauDevCode/rapidapi-microtools`.
4. Pick the API root directory from the table above.
5. Set environment to Python.
6. Set build command to `pip install -r requirements.txt`.
7. Set start command to `uvicorn main:app --host 0.0.0.0 --port $PORT`.
8. Set health check path to `/health`.
9. Deploy the service.
10. Open `/health`, `/docs`, and `/openapi.json` on the public URL.
11. Copy the public base URL into the matching RapidAPI listing.

## Local Commands Before Deploy

Run these from the repo root:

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

Run one API locally:

```powershell
cd contactverify-api
python -m pip install -r requirements.txt
uvicorn main:app --host 0.0.0.0 --port 8000
```

