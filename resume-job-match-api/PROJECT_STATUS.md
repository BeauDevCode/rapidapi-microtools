# Project Status: Resume Job Match API

## Built

- FastAPI app with OpenAPI docs.
- CORS middleware.
- Pydantic request and response models.
- Clean JSON validation errors.
- Input length limits and empty input handling.
- Deterministic skill, keyword, role, and tool extraction.
- Resume/job match scoring with safe recommendations.
- Bullet suggestion endpoint with accuracy warning.
- Dockerfile, requirements, README, and `.env.example`.
- Pytest coverage for health, valid requests, empty input, long input, and scoring behavior.

## How To Test

```bash
pip install -r requirements.txt
pytest
uvicorn main:app --host 0.0.0.0 --port 8000
```

## Docker

```bash
docker build -t resume-job-match-api .
docker run -p 8000:8000 resume-job-match-api
```

## Notes

- No paid APIs or AI model keys are required.
- The API is stateless and suitable for RapidAPI deployment.
