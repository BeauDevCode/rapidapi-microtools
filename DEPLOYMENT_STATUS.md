# Deployment Status

This repo is ready for Render deployment, but the services are not marked live until each public URL is created and tested.

| API | Render service name | Status | Base URL |
| --- | --- | --- | --- |
| ContactVerify API | `contactverify-api` | Ready for manual Render deployment | `TODO: paste deployed URL` |
| PromptShield AI Safety API | `promptshield-ai-safety-api` | Ready for manual Render deployment | `TODO: paste deployed URL` |
| Resume Job Match API | `resume-job-match-api` | Ready for manual Render deployment | `TODO: paste deployed URL` |
| Invoice & Receipt Text Parser API | `invoice-receipt-text-parser-api` | Ready for manual Render deployment | `TODO: paste deployed URL` |
| SEO Content Intelligence API | `seo-content-intelligence-api` | Ready for manual Render deployment | `TODO: paste deployed URL` |

## Render Settings

Use the same GitHub repo for all five services:

```text
BeauDevCode/rapidapi-microtools
```

Use these settings for each service:

```text
Build command: pip install -r requirements.txt
Start command: uvicorn main:app --host 0.0.0.0 --port $PORT
Health check path: /health
```

Set each service root directory to the matching API folder.

## Public URL Test Checklist

After each Render deployment, test:

- `GET /health`
- `GET /docs`
- `GET /openapi.json`
- Every POST endpoint listed in the matching `rapidapi-listings/*.md` file

Do not mark an API live or publish it on RapidAPI until all checks pass on the public URL.

