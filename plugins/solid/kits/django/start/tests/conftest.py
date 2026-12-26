import pytest
from django.core.cache import cache
from django.test import Client


@pytest.fixture(autouse=True)
def _limits_start_at_zero():
    cache.clear()


@pytest.fixture
def api(db) -> Client:
    return Client()
