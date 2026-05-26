# Project Status: SEO Content Intelligence API

## Built

- FastAPI app with OpenAPI docs.
- CORS middleware.
- Pydantic models and validation.
- Clean JSON validation errors.
- Input length limits and empty input handling.
- Keyword and phrase extraction.
- Readability scoring and reading level labels.
- SEO issue and recommendation generation.
- Meta description, SEO title, and slug generation.
- Dockerfile, requirements, README, and `.env.example`.
- Pytest coverage for health, valid requests, empty input, long input, content analysis, and meta generation.

## How To Test

```bash
pip install -r requirements.txt
pytest
uvicorn main:app --host 0.0.0.0 --port 8000
```

## Docker

```bash
docker build -t seo-content-intelligence-api .
docker run -p 8000:8000 seo-content-intelligence-api
```

## Notes

- No paid APIs or live SEO data providers are required.
- The API is stateless and suitable for RapidAPI deployment.
