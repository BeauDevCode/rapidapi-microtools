from fastapi.testclient import TestClient

from main import app


client = TestClient(app)


CONTENT = (
    "SaaS landing pages need clear SEO titles, readable content, internal links, and focused keywords. "
    "A practical SEO checklist helps teams improve search snippets, product positioning, and page structure. "
    "Teams should write concise sections, answer customer questions, and avoid keyword stuffing."
)


def test_health() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "seo-content-intelligence-api"}


def test_root() -> None:
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["docs"] == "/docs"


def test_extract_keywords() -> None:
    response = client.post("/extract-keywords", json={"text": CONTENT})
    assert response.status_code == 200
    data = response.json()
    assert data["word_count"] > 20
    assert "seo" in data["keywords"]
    assert data["phrases"]


def test_analyze_content_valid() -> None:
    response = client.post("/analyze-content", json={"title": "SEO Checklist for SaaS Landing Pages", "content": CONTENT})
    assert response.status_code == 200
    data = response.json()
    assert data["word_count"] > 20
    assert data["readability_score"] >= 0
    assert data["meta_description_suggestion"]


def test_analyze_content_reports_short_content() -> None:
    response = client.post("/analyze-content", json={"title": "Short", "content": "Tiny SEO note."})
    assert response.status_code == 200
    data = response.json()
    assert any("short" in issue.lower() for issue in data["issues"])


def test_generate_meta() -> None:
    response = client.post("/generate-meta", json={"title": "SEO Checklist for SaaS Landing Pages", "content": CONTENT})
    assert response.status_code == 200
    data = response.json()
    assert data["slug"] == "seo-checklist-for-saas-landing-pages"
    assert len(data["seo_title_options"]) >= 2
    assert data["meta_description"]


def test_empty_input() -> None:
    response = client.post("/extract-keywords", json={"text": " "})
    assert response.status_code == 422
    assert response.json()["error"] == "Validation error"


def test_too_long_input() -> None:
    response = client.post("/extract-keywords", json={"text": "x" * 30001})
    assert response.status_code == 422
    assert "30000" in response.json()["details"]
