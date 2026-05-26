# Resume Job Match API RapidAPI Listing

## Listing Basics

- API title: Resume Job Match API
- Short description: Extract skills and compare resume text to job descriptions for skill-gap guidance.
- Category: Business
- Tags/search keywords: resumes, recruiting, job matching, skills, career tools, applicant tracking, HR tech
- Deployed public base URL: `TODO: replace with deployed Render URL`
- Expected Render URL format: `https://resume-job-match-api.onrender.com`

## Long Description

Resume Job Match API helps resume builders, career apps, job boards, students, and recruiting workflows compare resume text against job descriptions. It extracts known skills, tools, roles, and keywords from text, returns overlap-based match scores, and suggests safe resume bullet directions. It does not make hiring decisions and should be used only for skill-gap guidance.

## Endpoint List

| Method | Path | Description |
| --- | --- | --- |
| GET | `/health` | Health check for uptime monitoring. |
| POST | `/extract-skills` | Extract skills, keywords, roles, and tools. |
| POST | `/match-resume` | Compare resume text with a job description. |
| POST | `/rewrite-bullets` | Suggest safe resume bullet improvements for a target role. |

## Request And Response Examples

### GET /health

Response:

```json
{
  "status": "ok",
  "service": "resume-job-match-api"
}
```

### POST /extract-skills

Request:

```json
{
  "text": "Python developer with FastAPI, PostgreSQL, Docker, and AWS experience."
}
```

Response:

```json
{
  "skills": ["aws", "docker", "fastapi", "postgresql", "python"],
  "keywords": ["python", "developer", "fastapi", "postgresql", "docker", "aws"],
  "roles": [],
  "tools": ["aws", "docker", "postgresql"]
}
```

### POST /match-resume

Request:

```json
{
  "resume": "Built Python APIs with FastAPI, PostgreSQL, Docker, and pytest.",
  "job_description": "Backend engineer needed with Python, FastAPI, AWS, Docker, SQL, and CI/CD."
}
```

Response:

```json
{
  "match_score": 50,
  "matched_skills": ["docker", "fastapi", "python"],
  "missing_skills": ["aws", "ci/cd", "sql"],
  "resume_keywords": ["built", "python", "apis", "fastapi", "postgresql", "docker", "pytest"],
  "job_keywords": ["backend", "engineer", "needed", "python", "fastapi", "aws", "docker", "sql", "ci"],
  "recommendation": "Moderate overlap. Consider adding accurate experience or projects related to: aws, ci/cd, sql."
}
```

### POST /rewrite-bullets

Request:

```json
{
  "resume_text": "Managed dashboards and cleaned customer data in SQL and Excel.",
  "target_role": "Data Analyst"
}
```

Response:

```json
{
  "suggested_bullets": [
    "Applied data analysis, excel, sql to support Data Analyst responsibilities and improve team workflows.",
    "Translated hands-on experience with data analysis into clear, role-relevant outcomes for Data Analyst work.",
    "Added metrics such as volume, time saved, quality improvements, or stakeholder impact where accurate."
  ],
  "keywords_to_add": ["analyst", "cleaned", "customer", "dashboards", "data"],
  "warning": "Only add skills or experience that are accurate."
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

Resume Job Match API provides skill extraction and skill-gap guidance only. It does not make hiring decisions, rank candidates for employment, verify credentials, or guarantee job outcomes.

## Final RapidAPI Test Checklist

- Replace the base URL placeholder with the deployed Render URL.
- Test `GET /health`.
- Test `POST /extract-skills`.
- Test `POST /match-resume`.
- Test `POST /rewrite-bullets`.
- Confirm all responses are valid JSON.
- Confirm pricing tiers are configured.
- Confirm no secrets are committed.

