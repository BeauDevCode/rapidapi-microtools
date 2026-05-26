from fastapi.testclient import TestClient

from main import app


client = TestClient(app)


def test_health() -> None:
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok", "service": "resume-job-match-api"}


def test_root() -> None:
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["docs"] == "/docs"


def test_extract_skills_valid() -> None:
    response = client.post(
        "/extract-skills",
        json={"text": "Senior Python developer using FastAPI, PostgreSQL, Docker, AWS, and pytest."},
    )
    assert response.status_code == 200
    data = response.json()
    assert "python" in data["skills"]
    assert "fastapi" in data["skills"]
    assert "docker" in data["tools"]


def test_extract_skills_empty_input() -> None:
    response = client.post("/extract-skills", json={"text": "   "})
    assert response.status_code == 422
    assert response.json()["error"] == "Validation error"


def test_extract_skills_too_long() -> None:
    response = client.post("/extract-skills", json={"text": "a" * 12001})
    assert response.status_code == 422
    assert "12000" in response.json()["details"]


def test_match_resume_scoring() -> None:
    response = client.post(
        "/match-resume",
        json={
            "resume": "Built Python FastAPI services with PostgreSQL, Docker, pytest, and AWS deployments.",
            "job_description": "Backend engineer with Python, FastAPI, SQL, Docker, AWS, CI/CD, and Kubernetes.",
        },
    )
    assert response.status_code == 200
    data = response.json()
    assert data["match_score"] >= 50
    assert "python" in data["matched_skills"]
    assert "kubernetes" in data["missing_skills"]
    assert "hire" not in data["recommendation"].lower()


def test_match_resume_empty_job_description() -> None:
    response = client.post("/match-resume", json={"resume": "Python", "job_description": ""})
    assert response.status_code == 422
    assert response.json()["error"] == "Validation error"


def test_rewrite_bullets_valid() -> None:
    response = client.post(
        "/rewrite-bullets",
        json={"resume_text": "Analyzed customer data with SQL, Excel, and Tableau.", "target_role": "Data Analyst"},
    )
    assert response.status_code == 200
    data = response.json()
    assert len(data["suggested_bullets"]) == 3
    assert data["warning"] == "Only add skills or experience that are accurate."


def test_rewrite_bullets_too_long_role() -> None:
    response = client.post(
        "/rewrite-bullets",
        json={"resume_text": "Python and SQL", "target_role": "x" * 121},
    )
    assert response.status_code == 422
