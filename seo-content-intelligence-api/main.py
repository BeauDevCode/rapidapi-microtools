import re
from collections import Counter
from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator


SERVICE_NAME = "seo-content-intelligence-api"
MAX_TEXT_LENGTH = 30000
MAX_TITLE_LENGTH = 180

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
    "was",
    "were",
    "will",
    "can",
    "has",
    "have",
    "not",
    "but",
    "about",
    "into",
    "their",
    "they",
    "our",
    "more",
    "all",
    "use",
    "using",
    "when",
    "how",
    "what",
    "why",
    "which",
    "than",
    "then",
}


def validate_text(value: str, field_name: str, max_length: int = MAX_TEXT_LENGTH) -> str:
    if value is None or not value.strip():
        raise ValueError(f"{field_name} must not be empty")
    if len(value) > max_length:
        raise ValueError(f"{field_name} must be {max_length} characters or fewer")
    return value.strip()


def words(text: str) -> list[str]:
    return re.findall(r"[a-zA-Z][a-zA-Z'-]{2,}", text.lower())


def split_sentences(text: str) -> list[str]:
    return [sentence.strip() for sentence in re.split(r"(?<=[.!?])\s+", text.strip()) if sentence.strip()]


def extract_keywords_from_text(text: str, limit: int = 12) -> list[str]:
    tokens = [word.strip("'") for word in words(text) if word not in STOPWORDS and len(word) > 2]
    counts = Counter(tokens)
    return [word for word, _ in counts.most_common(limit)]


def extract_phrases(text: str, limit: int = 8) -> list[str]:
    tokens = [word for word in words(text) if word not in STOPWORDS]
    phrases = []
    for size in (3, 2):
        for index in range(0, max(0, len(tokens) - size + 1)):
            phrase = " ".join(tokens[index : index + size])
            if len(set(phrase.split())) > 1:
                phrases.append(phrase)
    counts = Counter(phrases)
    return [phrase for phrase, _ in counts.most_common(limit)]


def syllable_count(word: str) -> int:
    word = word.lower()
    groups = re.findall(r"[aeiouy]+", word)
    count = len(groups)
    if word.endswith("e") and count > 1:
        count -= 1
    return max(1, count)


def readability_score(text: str) -> int:
    token_list = words(text)
    sentence_count = max(1, len(split_sentences(text)))
    syllables = sum(syllable_count(word) for word in token_list)
    word_count = max(1, len(token_list))
    flesch = 206.835 - 1.015 * (word_count / sentence_count) - 84.6 * (syllables / word_count)
    return round(max(0, min(100, flesch)))


def reading_level(score: int) -> str:
    if score >= 80:
        return "easy"
    if score >= 60:
        return "standard"
    if score >= 40:
        return "fairly difficult"
    return "difficult"


def strongest_sentence(content: str, keywords: list[str]) -> str:
    sentences = split_sentences(content)
    if not sentences:
        return ""
    keyword_set = set(keywords[:8])
    ranked = sorted(
        sentences,
        key=lambda sentence: sum(1 for word in words(sentence) if word in keyword_set),
        reverse=True,
    )
    return ranked[0]


def trim_meta(text: str, limit: int = 155) -> str:
    compact = re.sub(r"\s+", " ", text.strip())
    if len(compact) <= limit:
        return compact
    return compact[: limit - 1].rsplit(" ", 1)[0].rstrip(".,;:") + "."


def slugify(title: str) -> str:
    slug = re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")
    return slug[:80].strip("-") or "content"


class TextRequest(BaseModel):
    text: str = Field(..., examples=["Fast websites need clear content, useful headings, and focused keywords."])

    @field_validator("text")
    @classmethod
    def text_is_valid(cls, value: str) -> str:
        return validate_text(value, "text")


class ExtractKeywordsResponse(BaseModel):
    keywords: list[str]
    phrases: list[str]
    word_count: int


class AnalyzeContentRequest(BaseModel):
    title: str = Field(..., examples=["SEO Checklist for SaaS Landing Pages"])
    content: str = Field(..., examples=["A practical SEO checklist helps teams improve title tags, internal links, and readable page copy."])

    @field_validator("title")
    @classmethod
    def title_is_valid(cls, value: str) -> str:
        return validate_text(value, "title", MAX_TITLE_LENGTH)

    @field_validator("content")
    @classmethod
    def content_is_valid(cls, value: str) -> str:
        return validate_text(value, "content")


class AnalyzeContentResponse(BaseModel):
    word_count: int
    reading_level: str
    readability_score: int
    keywords: list[str]
    title_length: int
    meta_description_suggestion: str
    issues: list[str]
    recommendations: list[str]


class GenerateMetaRequest(BaseModel):
    title: str = Field(..., examples=["SEO Checklist for SaaS Landing Pages"])
    content: str = Field(..., examples=["This guide explains practical SEO checks for SaaS websites, from title tags to readable copy."])

    @field_validator("title")
    @classmethod
    def title_is_valid(cls, value: str) -> str:
        return validate_text(value, "title", MAX_TITLE_LENGTH)

    @field_validator("content")
    @classmethod
    def content_is_valid(cls, value: str) -> str:
        return validate_text(value, "content")


class GenerateMetaResponse(BaseModel):
    seo_title_options: list[str]
    meta_description: str
    slug: str
    keywords: list[str]


app = FastAPI(
    title="SEO Content Intelligence API",
    description="Deterministic keyword extraction, content analysis, readability checks, and meta suggestions.",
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
        "message": "Analyze content, extract keywords, and generate SEO metadata suggestions.",
        "docs": "/docs",
    }


@app.get("/health", tags=["General"], summary="Health check")
def health() -> dict[str, str]:
    return {"status": "ok", "service": SERVICE_NAME}


@app.post("/extract-keywords", response_model=ExtractKeywordsResponse, tags=["SEO Intelligence"], summary="Extract keywords and phrases")
def extract_keywords(request: TextRequest) -> ExtractKeywordsResponse:
    return ExtractKeywordsResponse(
        keywords=extract_keywords_from_text(request.text),
        phrases=extract_phrases(request.text),
        word_count=len(words(request.text)),
    )


@app.post("/analyze-content", response_model=AnalyzeContentResponse, tags=["SEO Intelligence"], summary="Analyze content SEO basics")
def analyze_content(request: AnalyzeContentRequest) -> AnalyzeContentResponse:
    token_count = len(words(request.content))
    keywords = extract_keywords_from_text(request.content)
    score = readability_score(request.content)
    issues: list[str] = []
    recommendations: list[str] = []

    if len(request.title) < 25:
        issues.append("Title may be too short for search snippets.")
        recommendations.append("Make the title more descriptive while keeping it readable.")
    if len(request.title) > 65:
        issues.append("Title may be too long for many search snippets.")
        recommendations.append("Shorten the title to focus on the primary topic.")
    if token_count < 250:
        issues.append("Content is short for a standalone SEO page or article.")
        recommendations.append("Add useful sections, examples, FAQs, or supporting details.")
    if keywords and not any(keyword in request.title.lower() for keyword in keywords[:3]):
        issues.append("Primary content keywords are not clearly reflected in the title.")
        recommendations.append("Include the main topic naturally in the title.")
    if score < 45:
        issues.append("Readability may be difficult for a broad audience.")
        recommendations.append("Use shorter sentences and simpler phrasing where possible.")
    if not issues:
        recommendations.append("Keep headings clear, add internal links, and avoid claiming guaranteed rankings.")

    return AnalyzeContentResponse(
        word_count=token_count,
        reading_level=reading_level(score),
        readability_score=score,
        keywords=keywords,
        title_length=len(request.title),
        meta_description_suggestion=trim_meta(strongest_sentence(request.content, keywords) or request.content),
        issues=issues,
        recommendations=recommendations,
    )


@app.post("/generate-meta", response_model=GenerateMetaResponse, tags=["SEO Intelligence"], summary="Generate SEO title, description, slug, and keywords")
def generate_meta(request: GenerateMetaRequest) -> GenerateMetaResponse:
    keywords = extract_keywords_from_text(request.content)
    primary = keywords[0].title() if keywords else request.title
    base_title = request.title.strip()
    meta = trim_meta(strongest_sentence(request.content, keywords) or request.content)
    title_options = [
        trim_meta(base_title, 60),
        trim_meta(f"{base_title}: Practical Guide", 60),
        trim_meta(f"{primary} Tips for Better Website Content", 60),
    ]
    return GenerateMetaResponse(
        seo_title_options=list(dict.fromkeys(title_options)),
        meta_description=meta,
        slug=slugify(base_title),
        keywords=keywords,
    )
