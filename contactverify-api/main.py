from typing import Any

import phonenumbers
from email_validator import EmailNotValidError, validate_email
from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field, field_validator


SERVICE_NAME = "contactverify-api"
MAX_EMAIL_LENGTH = 254
MAX_PHONE_LENGTH = 50
MAX_NAME_LENGTH = 120
SUPPORTED_COUNTRIES = {"US", "CA", "GB", "AU", "DE", "FR", "IN", "BR", "MX"}
DISPOSABLE_DOMAINS = {
    "mailinator.com",
    "10minutemail.com",
    "guerrillamail.com",
    "tempmail.com",
    "yopmail.com",
    "throwawaymail.com",
    "trashmail.com",
    "getnada.com",
    "dispostable.com",
}


def non_empty(value: str, field_name: str, max_length: int) -> str:
    if value is None or not value.strip():
        raise ValueError(f"{field_name} must not be empty")
    if len(value) > max_length:
        raise ValueError(f"{field_name} must be {max_length} characters or fewer")
    return value.strip()


def validate_country(value: str) -> str:
    country = non_empty(value, "country", 2).upper()
    if country not in SUPPORTED_COUNTRIES:
        raise ValueError(f"country must be one of: {', '.join(sorted(SUPPORTED_COUNTRIES))}")
    return country


def analyze_email(email: str) -> dict[str, Any]:
    warnings: list[str] = []
    normalized = email.strip().lower()
    domain = normalized.split("@")[-1] if "@" in normalized else ""
    is_valid_format = False

    try:
        result = validate_email(email, check_deliverability=False)
        normalized = result.normalized.lower()
        domain = result.domain.lower()
        is_valid_format = True
    except EmailNotValidError as exc:
        warnings.append(str(exc))

    is_disposable = domain in DISPOSABLE_DOMAINS
    if is_disposable:
        warnings.append("Email domain appears to be disposable or temporary.")
    if is_valid_format:
        warnings.append("Format is valid, but inbox deliverability is not verified.")

    return {
        "email": email,
        "is_valid_format": is_valid_format,
        "domain": domain,
        "is_disposable": is_disposable,
        "normalized": normalized,
        "warnings": warnings,
    }


def analyze_phone(phone: str, country: str) -> dict[str, Any]:
    warnings: list[str] = []
    try:
        parsed = phonenumbers.parse(phone, country)
        is_possible = phonenumbers.is_possible_number(parsed)
        is_valid = phonenumbers.is_valid_number(parsed)
        if not is_possible:
            warnings.append("Phone number is not possible for the selected country.")
        elif not is_valid:
            warnings.append("Phone number is possible but not confirmed valid for the selected country.")
        normalized_e164 = phonenumbers.format_number(parsed, phonenumbers.PhoneNumberFormat.E164) if is_possible else ""
        national_format = phonenumbers.format_number(parsed, phonenumbers.PhoneNumberFormat.NATIONAL) if is_possible else ""
    except phonenumbers.NumberParseException as exc:
        is_possible = False
        normalized_e164 = ""
        national_format = ""
        warnings.append(str(exc))

    return {
        "input": phone,
        "is_possible": is_possible,
        "normalized_e164": normalized_e164,
        "national_format": national_format,
        "country": country,
        "warnings": warnings,
    }


class ValidateEmailRequest(BaseModel):
    email: str = Field(..., examples=["Jane.Doe+signup@example.com"])

    @field_validator("email")
    @classmethod
    def email_is_valid(cls, value: str) -> str:
        return non_empty(value, "email", MAX_EMAIL_LENGTH)


class ValidateEmailResponse(BaseModel):
    email: str
    is_valid_format: bool
    domain: str
    is_disposable: bool
    normalized: str
    warnings: list[str]


class ValidatePhoneRequest(BaseModel):
    phone: str = Field(..., examples=["(415) 555-1212"])
    country: str = Field("US", examples=["US"])

    @field_validator("phone")
    @classmethod
    def phone_is_valid(cls, value: str) -> str:
        return non_empty(value, "phone", MAX_PHONE_LENGTH)

    @field_validator("country")
    @classmethod
    def country_is_valid(cls, value: str) -> str:
        return validate_country(value)


class ValidatePhoneResponse(BaseModel):
    input: str
    is_possible: bool
    normalized_e164: str
    national_format: str
    country: str
    warnings: list[str]


class CleanContactRequest(BaseModel):
    name: str = Field(..., examples=["  jane DOE  "])
    email: str = Field(..., examples=["jane@example.com"])
    phone: str = Field(..., examples=["4155551212"])
    country: str = Field("US", examples=["US"])

    @field_validator("name")
    @classmethod
    def name_is_valid(cls, value: str) -> str:
        return non_empty(value, "name", MAX_NAME_LENGTH)

    @field_validator("email")
    @classmethod
    def email_is_valid(cls, value: str) -> str:
        return non_empty(value, "email", MAX_EMAIL_LENGTH)

    @field_validator("phone")
    @classmethod
    def phone_is_valid(cls, value: str) -> str:
        return non_empty(value, "phone", MAX_PHONE_LENGTH)

    @field_validator("country")
    @classmethod
    def country_is_valid(cls, value: str) -> str:
        return validate_country(value)


class CleanEmailResult(BaseModel):
    normalized: str
    is_valid_format: bool
    is_disposable: bool


class CleanPhoneResult(BaseModel):
    normalized_e164: str
    is_possible: bool


class CleanContactResponse(BaseModel):
    name: str
    email: CleanEmailResult
    phone: CleanPhoneResult
    quality_score: int
    warnings: list[str]


app = FastAPI(
    title="ContactVerify API",
    description="Email format validation, phone normalization, disposable-domain checks, and contact cleanup.",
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
        "message": "Validate and clean email, phone, and contact data.",
        "docs": "/docs",
    }


@app.get("/health", tags=["General"], summary="Health check")
def health() -> dict[str, str]:
    return {"status": "ok", "service": SERVICE_NAME}


@app.post("/validate-email", response_model=ValidateEmailResponse, tags=["Contact Validation"], summary="Validate email format and disposable domain")
def validate_email_endpoint(request: ValidateEmailRequest) -> ValidateEmailResponse:
    return ValidateEmailResponse(**analyze_email(request.email))


@app.post("/validate-phone", response_model=ValidatePhoneResponse, tags=["Contact Validation"], summary="Validate and normalize phone number")
def validate_phone_endpoint(request: ValidatePhoneRequest) -> ValidatePhoneResponse:
    return ValidatePhoneResponse(**analyze_phone(request.phone, request.country))


@app.post("/clean-contact", response_model=CleanContactResponse, tags=["Contact Validation"], summary="Clean combined contact data")
def clean_contact(request: CleanContactRequest) -> CleanContactResponse:
    email = analyze_email(request.email)
    phone = analyze_phone(request.phone, request.country)
    warnings = email["warnings"] + phone["warnings"]

    score = 20
    if request.name.strip():
        score += 20
    if email["is_valid_format"]:
        score += 25
    if not email["is_disposable"]:
        score += 10
    if phone["is_possible"]:
        score += 25

    cleaned_name = " ".join(part.capitalize() for part in request.name.split())
    return CleanContactResponse(
        name=cleaned_name,
        email=CleanEmailResult(
            normalized=email["normalized"],
            is_valid_format=email["is_valid_format"],
            is_disposable=email["is_disposable"],
        ),
        phone=CleanPhoneResult(normalized_e164=phone["normalized_e164"], is_possible=phone["is_possible"]),
        quality_score=max(0, min(100, score)),
        warnings=warnings,
    )
