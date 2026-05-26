import re
from collections import Counter
from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator


SERVICE_NAME = "resume-job-match-api"
MAX_TEXT_LENGTH = 12000
MAX_ROLE_LENGTH = 120


SKILL_TERMS = {
    "python",
    "javascript",
    "typescript",
    "java",
    "go",
    "golang",
    "rust",
    "c++",
    "c#",
    "sql",
    "html",
    "css",
    "react",
    "vue",
    "angular",
    "node.js",
    "node",
    "express",
    "fastapi",
    "django",
    "flask",
    "spring",
    "rails",
    "laravel",
    "pandas",
    "numpy",
    "scikit-learn",
    "machine learning",
    "data analysis",
    "data visualization",
    "etl",
    "airflow",
    "spark",
    "kafka",
    "rest api",
    "graphql",
    "microservices",
    "api design",
    "unit testing",
    "pytest",
    "ci/cd",
    "devops",
    "linux",
    "docker",
    "kubernetes",
    "terraform",
    "aws",
    "azure",
    "gcp",
    "postgresql",
    "mysql",
    "mongodb",
    "redis",
    "elasticsearch",
    "snowflake",
    "bigquery",
    "git",
    "github",
    "gitlab",
    "agile",
    "scrum",
    "product management",
    "project management",
    "salesforce",
    "hubspot",
    "excel",
    "power bi",
    "tableau",
    "figma",
    "seo",
    "content strategy",
    "copywriting",
    "analytics",
    "a/b testing",
    "customer success",
    "lead generation",
}

TOOLS = {
    "docker",
    "kubernetes",
    "terraform",
    "aws",
    "azure",
    "gcp",
    "github",
    "gitlab",
    "postgresql",
    "mysql",
    "mongodb",
    "redis",
    "snowflake",
    "bigquery",
    "tableau",
    "power bi",
    "salesforce",
    "hubspot",
    "figma",
    "excel",
    "airflow",
    "spark",
    "kafka",
}

ROLES = {
    "software engineer",
    "frontend developer",
    "backend developer",
    "full stack developer",
    "data analyst",
    "data engineer",
    "data scientist",
    "machine learning engineer",
    "devops engineer",
    "product manager",
    "project manager",
    "business analyst",
    "qa engineer",
    "marketing manager",
    "content strategist",
    "customer success manager",
    "sales development representative",
    "account executive",
    "recruiter",
}

STOPWORDS = {
    "the",
    "and",
    "for",
    "with",
    "that",
    "this",
    "from",
    "your",
    "you",
    "are",
    "will",
    "our",
    "have",
    "has",
    "job",
    "role",
    "work",
    "team",
    "using",
    "use",
    "years",
    "experience",
    "skills",
    "candidate",
    "responsibilities",
}


def normalize_text(text: str) -> str:
    return re.sub(r"\s+", " ", text.strip().lower())


def validate_text(value: str, field_name: str, max_length: int = MAX_TEXT_LENGTH) -> str:
    if value is None or not value.strip():
        raise ValueError(f"{field_name} must not be empty")
    if len(value) > max_length:
        raise ValueError(f"{field_name} must be {max_length} characters or fewer")
    return value.strip()


def find_terms(text: str, terms: set[str]) -> list[str]:
    normalized = normalize_text(text)
    found = []
    for term in sorted(terms):
        pattern = r"(?<![a-z0-9+#])" + re.escape(term.lower()) + r"(?![a-z0-9+#])"
        if re.search(pattern, normalized):
            found.append(term)
    return found


def extract_keywords(text: str, limit: int = 12) -> list[str]:
    words = re.findall(r"[a-zA-Z][a-zA-Z+#.\-]{2,}", text.lower())
    tokens = [word.strip("-") for word in words if word not in STOPWORDS and len(word) > 2]
    counts = Counter(tokens)
    return [word for word, _ in counts.most_common(limit)]


def recommendation_for(score: int, missing: list[str], matched: list[str]) -> str:
    if score >= 85:
        return "Strong skill overlap. Review the matched skills and tailor examples to the target role."
    if score >= 60:
        return "Good overlap. Strengthen the resume by showing measurable examples for the missing or lightly represented skills."
    if score >= 35:
        missing_text = ", ".join(missing[:5]) if missing else "the target role requirements"
        return f"Moderate overlap. Consider adding accurate experience or projects related to: {missing_text}."
    if matched:
        return "Limited overlap. Use this as skill-gap guidance and add only accurate, evidence-backed experience."
    return "Very limited overlap. This looks like a different skill profile; do not infer hiring fit from this score alone."


class TextRequest(BaseModel):
    text: str = Field(..., examples=["Python developer with FastAPI, PostgreSQL, Docker, and AWS experience."])

    @field_validator("text")
    @classmethod
    def text_is_valid(cls, value: str) -> str:
        return validate_text(value, "text")


class ExtractSkillsResponse(BaseModel):
    skills: list[str]
    keywords: list[str]
    roles: list[str]
    tools: list[str]


class MatchResumeRequest(BaseModel):
    resume: str = Field(..., examples=["Built Python APIs with FastAPI, PostgreSQL, Docker, and pytest."])
    job_description: str = Field(..., examples=["Backend engineer needed with Python, FastAPI, AWS, Docker, SQL, and CI/CD."])

    @field_validator("resume")
    @classmethod
    def resume_is_valid(cls, value: str) -> str:
        return validate_text(value, "resume")

    @field_validator("job_description")
    @classmethod
    def job_description_is_valid(cls, value: str) -> str:
        return validate_text(value, "job_description")


class MatchResumeResponse(BaseModel):
    match_score: int
    matched_skills: list[str]
    missing_skills: list[str]
    resume_keywords: list[str]
    job_keywords: list[str]
    recommendation: str


class RewriteBulletsRequest(BaseModel):
    resume_text: str = Field(..., examples=["Managed dashboards and cleaned customer data in SQL and Excel."])
    target_role: str = Field(..., examples=["Data Analyst"])

    @field_validator("resume_text")
    @classmethod
    def resume_text_is_valid(cls, value: str) -> str:
        return validate_text(value, "resume_text")

    @field_validator("target_role")
    @classmethod
    def target_role_is_valid(cls, value: str) -> str:
        return validate_text(value, "target_role", MAX_ROLE_LENGTH)


class RewriteBulletsResponse(BaseModel):
    suggested_bullets: list[str]
    keywords_to_add: list[str]
    warning: str


app = FastAPI(
    title="Resume Job Match API",
    description="Skill extraction, resume-to-job matching, and safe resume bullet rewrite suggestions for career tools.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(_: Any, exc: RequestValidationError) -> JSONResponse:
    return JSONResponse(
        status_code=422,
        content={"error": "Validation error", "details": "; ".join(str(error["msg"]) for error in exc.errors())},
    )


@app.exception_handler(HTTPException)
async def http_exception_handler(_: Any, exc: HTTPException) -> JSONResponse:
    return JSONResponse(status_code=exc.status_code, content={"error": "Request error", "details": str(exc.detail)})


@app.get("/", tags=["General"], summary="API overview")
def root() -> dict[str, str]:
    return {
        "service": SERVICE_NAME,
        "message": "Resume skill extraction, job match scoring, and resume bullet guidance.",
        "docs": "/docs",
    }


@app.get("/health", tags=["General"], summary="Health check")
def health() -> dict[str, str]:
    return {"status": "ok", "service": SERVICE_NAME}


@app.post("/extract-skills", response_model=ExtractSkillsResponse, tags=["Resume Intelligence"], summary="Extract skills and role signals")
def extract_skills(request: TextRequest) -> ExtractSkillsResponse:
    return ExtractSkillsResponse(
        skills=find_terms(request.text, SKILL_TERMS),
        keywords=extract_keywords(request.text),
        roles=find_terms(request.text, ROLES),
        tools=find_terms(request.text, TOOLS),
    )


@app.post("/match-resume", response_model=MatchResumeResponse, tags=["Resume Intelligence"], summary="Compare resume text with a job description")
def match_resume(request: MatchResumeRequest) -> MatchResumeResponse:
    resume_skills = set(find_terms(request.resume, SKILL_TERMS))
    job_skills = set(find_terms(request.job_description, SKILL_TERMS))
    matched = sorted(resume_skills & job_skills)
    missing = sorted(job_skills - resume_skills)

    if job_skills:
        score = round((len(matched) / len(job_skills)) * 100)
    else:
        resume_keywords = set(extract_keywords(request.resume, 20))
        job_keywords_set = set(extract_keywords(request.job_description, 20))
        score = round((len(resume_keywords & job_keywords_set) / max(len(job_keywords_set), 1)) * 100)

    return MatchResumeResponse(
        match_score=max(0, min(100, score)),
        matched_skills=matched,
        missing_skills=missing,
        resume_keywords=extract_keywords(request.resume),
        job_keywords=extract_keywords(request.job_description),
        recommendation=recommendation_for(score, missing, matched),
    )


@app.post("/rewrite-bullets", response_model=RewriteBulletsResponse, tags=["Resume Intelligence"], summary="Suggest safe resume bullets for a target role")
def rewrite_bullets(request: RewriteBulletsRequest) -> RewriteBulletsResponse:
    skills = find_terms(request.resume_text, SKILL_TERMS)
    keywords = extract_keywords(request.resume_text, 8)
    role = request.target_role.strip()
    primary_terms = skills[:5] or keywords[:5]

    suggested = []
    if primary_terms:
        suggested.append(f"Applied {', '.join(primary_terms[:3])} to support {role} responsibilities and improve team workflows.")
        suggested.append(f"Translated hands-on experience with {primary_terms[0]} into clear, role-relevant outcomes for {role} work.")
    else:
        suggested.append(f"Summarized relevant experience for {role} with measurable outcomes and accurate scope.")

    suggested.append("Added metrics such as volume, time saved, quality improvements, or stakeholder impact where accurate.")

    role_terms = set(find_terms(role, SKILL_TERMS)) | set(find_terms(role, ROLES))
    keywords_to_add = sorted((role_terms | set(keywords[:5])) - set(skills))[:8]

    return RewriteBulletsResponse(
        suggested_bullets=suggested,
        keywords_to_add=keywords_to_add,
        warning="Only add skills or experience that are accurate.",
    )
