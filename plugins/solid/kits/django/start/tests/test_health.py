"""What a host asks to know whether the server is alive."""

import pytest
from django.db import OperationalError, connection
from django.test import Client


@pytest.mark.django_db
def test_alive():
    assert Client().get("/api/health").json() == {"status": "ok"}


@pytest.mark.django_db
def test_a_database_that_does_not_answer_is_not_alive(monkeypatch):
    def broken(*_args, **_words):
        raise OperationalError("could not connect as somebody")

    monkeypatch.setattr(connection, "cursor", broken)
    answer = Client(raise_request_exception=False).get("/api/health")
    assert answer.status_code == 500
    assert b"somebody" not in answer.content


@pytest.mark.django_db
def test_online_it_answers_only_to_its_own_name_with_https(settings):
    settings.ALLOWED_HOSTS, settings.SECURE_SSL_REDIRECT = ["shop.example"], True
    settings.SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")

    def ask(**headers: str) -> int:
        return Client().get("/api/health", **headers).status_code

    assert ask(HTTP_HOST="shop.example", HTTP_X_FORWARDED_PROTO="https") == 200
    assert ask(HTTP_HOST="shop.example") == 301
    assert ask(HTTP_HOST="localhost", HTTP_X_FORWARDED_PROTO="https") == 400
