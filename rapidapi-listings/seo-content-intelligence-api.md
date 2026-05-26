# SEO Content Intelligence API RapidAPI Listing

## Listing Basics

- API title: SEO Content Intelligence API
- Short description: Analyze content, extract keywords, and generate SEO metadata suggestions without paid AI calls.
- Category: Marketing
- Tags/search keywords: SEO, content analysis, keywords, meta description, readability, blogging, ecommerce, marketing automation
- Deployed public base URL: `TODO: replace with deployed Render URL`
- Expected Render URL format: `https://seo-content-intelligence-api.onrender.com`

## Long Description

SEO Content Intelligence API gives blogs, ecommerce teams, agencies, and site builders deterministic SEO basics without paid AI calls. It extracts keywords and phrases, checks title length and readability, suggests meta descriptions, and returns practical issues and recommendations. It does not guarantee search rankings.

## Endpoint List

| Method | Path | Description |
| --- | --- | --- |
| GET | `/health` | Health check for uptime monitoring. |
| POST | `/extract-keywords` | Extract keywords, phrases, and word count. |
| POST | `/analyze-content` | Analyze SEO basics and readability. |
| POST | `/generate-meta` | Generate title options, meta description, slug, and keywords. |

## Request And Response Examples

### GET /health

Response:

```json
{
  "status": "ok",
  "service": "seo-content-intelligence-api"
}
```

### POST /extract-keywords

Request:

```json
{
  "text": "Fast websites need clear content, useful headings, and focused keywords."
}
```

Response:

```json
{
  "keywords": ["fast", "websites", "need", "clear", "content", "useful", "headings", "focused", "keywords"],
  "phrases": ["fast websites need", "websites need clear", "need clear content"],
  "word_count": 9
}
```

### POST /analyze-content

Request:

```json
{
  "title": "SEO Checklist for SaaS Landing Pages",
  "content": "A practical SEO checklist helps teams improve title tags, internal links, and readable page copy."
}
```

Response:

```json
{
  "word_count": 14,
  "reading_level": "standard",
  "readability_score": 69,
  "keywords": ["practical", "seo", "checklist", "helps", "teams", "improve", "title", "tags", "internal", "links", "readable", "page"],
  "title_length": 36,
  "meta_description_suggestion": "A practical SEO checklist helps teams improve title tags, internal links, and readable page copy.",
  "issues": ["Content is short for a standalone SEO page or article."],
  "recommendations": ["Add useful sections, examples, FAQs, or supporting details."]
}
```

### POST /generate-meta

Request:

```json
{
  "title": "SEO Checklist for SaaS Landing Pages",
  "content": "This guide explains practical SEO checks for SaaS websites, from title tags to readable copy."
}
```

Response:

```json
{
  "seo_title_options": [
    "SEO Checklist for SaaS Landing Pages",
    "SEO Checklist for SaaS Landing Pages: Practical Guide",
    "Guide Tips for Better Website Content"
  ],
  "meta_description": "This guide explains practical SEO checks for SaaS websites, from title tags to readable copy.",
  "slug": "seo-checklist-for-saas-landing-pages",
  "keywords": ["guide", "explains", "practical", "seo", "checks", "saas", "websites", "title", "tags", "readable", "copy"]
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

SEO Content Intelligence API provides deterministic content analysis and metadata suggestions. It does not guarantee search rankings, traffic, conversions, or compliance with any search engine policy.

## Final RapidAPI Test Checklist

- Replace the base URL placeholder with the deployed Render URL.
- Test `GET /health`.
- Test `POST /extract-keywords`.
- Test `POST /analyze-content`.
- Test `POST /generate-meta`.
- Confirm all responses are valid JSON.
- Confirm pricing tiers are configured.
- Confirm no secrets are committed.

