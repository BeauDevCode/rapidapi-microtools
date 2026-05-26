# Project Status: PromptShield AI Safety API

## Built

- FastAPI app with OpenAPI docs.
- CORS middleware.
- Pydantic models and validation.
- Clean JSON validation errors.
- Input length limits and empty input handling.
- Prompt-injection heuristic detection.
- PII and secret-like redaction.
- Combined prompt analysis with token estimate.
- Dockerfile, requirements, README, and `.env.example`.
- Pytest coverage for health, valid requests, empty input, long input, redaction, and risk scoring.

## How To Test

```bash
pip install -r requirements.txt
pytest
uvicorn main:app --host 0.0.0.0 --port 8000
```

## Docker

```bash
docker build -t promptshield-ai-safety-api .
docker run -p 8000:8000 promptshield-ai-safety-api
```

## Notes

- No paid APIs or model keys are required.
- The API is stateless and suitable for RapidAPI deployment.
