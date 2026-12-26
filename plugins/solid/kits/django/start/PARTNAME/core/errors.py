"""The one shape of every error: {"status_code", "message", "error_code", "details"}."""

from typing import Any

from django.http import Http404, HttpRequest, HttpResponse
from ninja import NinjaAPI
from ninja.errors import AuthenticationError, HttpError, ValidationError


class RuleError(Exception):
    """A rule of the spec says no. `error_code` stands in PLAN.md section 4."""

    def __init__(self, error_code: str, message: str, status_code: int = 409, details: Any = None):
        super().__init__(message)
        self.error_code, self.message, self.status_code, self.details = error_code, message, status_code, details


def install(api: NinjaAPI) -> None:
    def answer(request: HttpRequest, status_code: int, error_code: str, message: str, details: Any = None) -> HttpResponse:
        return api.create_response(request, {"status_code": status_code, "message": message, "error_code": error_code, "details": details}, status=status_code)

    api.add_exception_handler(RuleError, lambda request, error: answer(request, error.status_code, error.error_code, error.message, error.details))
    # Only where and why: the wrong value itself may be personal data.
    api.add_exception_handler(
        ValidationError,
        lambda request, error: answer(
            request, 422, "validation_error", "Please check the marked fields.", [{"field": ".".join(map(str, item["loc"][1:])), "problem": item["type"]} for item in error.errors]
        ),
    )
    api.add_exception_handler(AuthenticationError, lambda request, error: answer(request, 401, "not_logged_in", "Please log in."))
    api.add_exception_handler(Http404, lambda request, error: answer(request, 404, "not_found", "Not found."))
    api.add_exception_handler(HttpError, lambda request, error: answer(request, error.status_code, "too_many_requests" if error.status_code == 429 else "http_error", str(error)))
