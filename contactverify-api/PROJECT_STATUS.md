# Project Status: ContactVerify API

## Built

- FastAPI app with OpenAPI docs.
- CORS middleware.
- Pydantic models and validation.
- Clean JSON validation errors.
- Input length limits and empty input handling.
- Email format validation with `email-validator`.
- Phone parsing and E.164 formatting with `phonenumbers`.
- Built-in disposable email domain list.
- Contact quality scoring.
- Dockerfile, requirements, README, and `.env.example`.
- Pytest coverage for health, valid requests, empty input, long input, disposable domains, country validation, and scoring behavior.

## How To Test

```bash
pip install -r requirements.txt
pytest
uvicorn main:app --host 0.0.0.0 --port 8000
```

## Docker

```bash
docker build -t contactverify-api .
docker run -p 8000:8000 contactverify-api
```

## Notes

- No paid APIs are required.
- The API is stateless and suitable for RapidAPI deployment.
