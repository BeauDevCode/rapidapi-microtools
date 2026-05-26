# SEO Content Intelligence API

Deterministic keyword extraction, SEO content checks, readability scoring, and meta tag suggestions for blogs, ecommerce sites, agencies, CMS tools, and website builders.

## Overview

SEO Content Intelligence API analyzes text without paid AI calls. It extracts keywords and phrases, estimates readability, checks common content issues, and generates SEO title, meta description, and slug suggestions. It does not claim guaranteed rankings.

## Why People Use It

- Add SEO basics to a CMS or blog editor.
- Generate metadata suggestions in content workflows.
- Flag thin content, long titles, and readability problems.
- Extract keywords for internal linking or content planning.

## Endpoints

| Method | Path | Description |
| --- | --- | --- |
| GET | `/` | API overview |
| GET | `/health` | Health check |
| POST | `/extract-keywords` | Extract keywords, phrases, and word count |
| POST | `/analyze-content` | Analyze readability, title length, issues, and recommendations |
| POST | `/generate-meta` | Generate SEO title options, meta description, slug, and keywords |

## Input Examples

```json
{
  "text": "SaaS landing pages need clear SEO titles, readable content, internal links, and focused keywords."
}
```

```json
{
  "title": "SEO Checklist for SaaS Landing Pages",
  "content": "A practical SEO checklist helps teams improve search snippets, product positioning, and page structure."
}
```

## Output Examples

```json
{
  "keywords": ["seo", "saas", "landing"],
  "phrases": ["saas landing pages", "clear seo titles"],
  "word_count": 42
}
```

## Curl Examples

```bash
curl -X POST http://localhost:8000/generate-meta \
  -H "Content-Type: application/json" \
  -d '{"title":"SEO Checklist for SaaS Landing Pages","content":"SaaS landing pages need clear SEO titles and useful content."}'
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
docker build -t seo-content-intelligence-api .
docker run -p 8000:8000 seo-content-intelligence-api
```

## Deployment Notes

- Render: build command `pip install -r requirements.txt`, start command `uvicorn main:app --host 0.0.0.0 --port $PORT`.
- Railway: deploy from GitHub and use `$PORT`.
- Fly.io: deploy with the included Dockerfile.

## RapidAPI Listing

- Title: SEO Content Intelligence API
- Category: SEO / Text Analysis / Marketing
- Tags: SEO, keywords, meta description, content analysis, readability, blogging, ecommerce
- Short description: Analyze text for SEO basics, extract keywords, and generate metadata without paid AI calls.
- Long description: SEO Content Intelligence API helps CMS tools, agencies, ecommerce sites, and content teams add deterministic SEO checks to their workflows. It extracts keywords, estimates readability, flags practical issues, and generates title/meta/slug suggestions.

## Suggested Pricing

- Free: 50 requests/month
- Starter: $5/month, 1,000 requests/month
- Pro: $19/month, 20,000 requests/month
- Business: $49/month, 100,000 requests/month

Pricing can be adjusted after real usage data.

## Common Customer Use Cases

- Blog editor SEO suggestions.
- Ecommerce product content review.
- Agency content QA.
- CMS metadata generation.
- Internal linking keyword extraction.

## Limitations

- No live SERP, backlink, or search volume data.
- No guaranteed ranking claims.
- Readability and keyword extraction are heuristic.

## Changelog

- 1.0.0: Initial MVP with keyword extraction, content analysis, and metadata generation endpoints.
