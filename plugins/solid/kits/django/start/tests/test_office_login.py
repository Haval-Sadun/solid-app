"""The office page: wrong passwords are limited."""

from datetime import timedelta

import pytest
from axes.models import AccessAttempt
from django.contrib.auth import get_user_model
from django.test import Client
from django.utils import timezone

RIGHT, LOGIN = "a-long-and-right-password", "/admin/login/"


@pytest.fixture
def owner(db, settings):
    settings.PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]  # only here: the real one is slow on purpose
    return get_user_model().objects.create_superuser("owner", "owner@example.com", RIGHT)


def log_in(password: str, address: str = "203.0.113.5", made_up: str = "") -> int:
    forwarded = f"{made_up}, {address}" if made_up else address
    return Client(REMOTE_ADDR="10.0.0.1", HTTP_X_FORWARDED_FOR=forwarded).post(LOGIN, {"username": "owner", "password": password}).status_code


def test_the_right_password_opens_the_office_page(owner):
    assert log_in(RIGHT) == 302


def test_after_five_wrong_passwords_even_the_right_one_waits(owner):
    assert [log_in("wrong") for _ in range(4)] == [200] * 4
    assert log_in("wrong") == 429
    assert log_in(RIGHT) == 429


def test_a_made_up_address_does_not_get_round_the_limit(owner):
    for number in range(5):
        log_in("wrong", made_up=f"198.51.100.{number}")
    assert log_in(RIGHT, made_up="198.51.100.99") == 429


def test_nobody_can_lock_the_owner_out_from_somewhere_else(owner):
    for _ in range(6):
        log_in("wrong", address="198.51.100.7")
    assert log_in(RIGHT) == 302


def test_after_the_wait_the_owner_gets_in_and_nothing_is_kept(owner):
    for _ in range(5):
        log_in("wrong")
    past = timezone.now() - timedelta(minutes=16)
    AccessAttempt.objects.update(attempt_time=past)
    for attempt in AccessAttempt.objects.all():
        if hasattr(attempt, "expiration"):
            attempt.expiration.expires_at = past
            attempt.expiration.save()
    assert log_in(RIGHT) == 302
    assert AccessAttempt.objects.count() == 0
