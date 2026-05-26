# Resume Job Match API

Skill extraction, resume-to-job matching, and safe resume bullet guidance for resume builders, job boards, student career tools, recruiter utilities, and SaaS products.

## Overview

This API compares resume/profile text against job descriptions using a curated dictionary of common skills, tools, frameworks, cloud platforms, databases, and role terms. It does not make hiring decisions and should be used only for skill-gap guidance.

## Why People Use It

- Show candidates which skills from a job description are already represented in their resume.
- Power resume builder feedback without requiring an expensive AI model.
- Help job boards and career tools provide lightweight match insights.
- Give recruiters and education platforms normalized skill extraction.

## Endpoints

| Method | Path | Description |
| --- | --- | --- |
| GET | `/` | API overview |
| GET | `/health` | Health check |
| POST | `/extract-skills` | Extract skills, keywords, roles, and tools from text |
| POST | `/match-resume` | Compare resume text to a job description |
| POST | `/rewrite-bullets` | Suggest safe resume bullet rewrites for a target role |

## Input Examples

### Extract Skills

```json
{
  "text": "Senior Python developer using FastAPI, PostgreSQL, Docker, AWS, and pytest."
}
```

### Match Resume

```json
{
  "resume": "Built Python FastAPI services with PostgreSQL, Docker, pytest, and AWS deployments.",
  "job_description": "Backend engineer with Python, FastAPI, SQL, Docker, AWS, CI/CD, and Kubernetes."
}
```

### Rewrite Bullets

```json
{
  "resume_text": "Analyzed customer data with SQL, Excel, and Tableau.",
  "target_role": "Data Analyst"
}
```

## Output Examples

```json
{
  "match_score": 71,
  "matched_skills": ["aws", "docker", "fastapi", "python", "sql"],
  "missing_skills": ["ci/cd", "kubernetes"],
  "resume_keywords": ["built", "python", "fastapi"],
  "job_keywords": ["backend", "engineer", "python"],
  "recommendation": "Good overlap. Strengthen the resume by showing measurable examples for the missing or lightly represented skills."
}
```

## Curl Examples

```bash
curl -X POST http://localhost:8000/match-resume \
  -H "Content-Type: application/json" \
  -d '{"resume":"Python FastAPI Docker AWS","job_description":"Python FastAPI Docker AWS Kubernetes"}'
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
docker build -t resume-job-match-api .
docker run -p 8000:8000 resume-job-match-api
```

## Deployment Notes

- Render: create a Web Service, set build command `pip install -r requirements.txt`, and start command `uvicorn main:app --host 0.0.0.0 --port $PORT`.
- Railway: deploy from GitHub and use the same start command with `$PORT`.
- Fly.io: use the included Dockerfile and expose port `8000`.

## RapidAPI Listing

- Title: Resume Job Match API
- Category: Jobs / HR / Text Analysis
- Tags: resume, job matching, skills, recruiting, career, HR, text analysis
- Short description: Compare resumes with job descriptions and extract skills using deterministic, no-AI-key text analysis.
- Long description: Resume Job Match API helps resume builders, job boards, education platforms, and recruiter tools extract skills and compare profile text against job descriptions. It returns overlap scores, matched skills, missing skills, keywords, and safe improvement guidance. It does not make hiring decisions and does not require paid AI models.

## Suggested Pricing

- Free: 50 requests/month
- Starter: $5/month, 1,000 requests/month
- Pro: $19/month, 20,000 requests/month
- Business: $49/month, 100,000 requests/month

Pricing can be adjusted after real usage data.

## Common Customer Use Cases

- Resume builder feedback.
- Job board candidate profile enrichment.
- Student career readiness tools.
- Recruiter pre-screening support without hiring recommendations.
- CRM profile tagging for talent communities.

## Limitations

- Uses deterministic dictionaries and keyword overlap.
- Does not verify employment history or proficiency.
- Does not make hiring decisions.
- Match score is skill-gap guidance only.

## Changelog

- 1.0.0: Initial MVP with health, skill extraction, resume matching, and bullet guidance endpoints.
