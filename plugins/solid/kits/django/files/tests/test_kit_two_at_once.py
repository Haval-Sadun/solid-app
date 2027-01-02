"""Two people want the last place in the same second: which ways hold in PostgreSQL, and which one only looks right. Kit file, replaced by updates."""

from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier

import pytest
from django.db import IntegrityError, connection, models, transaction
from django.test.utils import isolate_apps

from database import VERSION

pytestmark = pytest.mark.skipif(connection.vendor != "postgresql", reason="a product that still runs on SQLite, where only one can write at a time")
TIMES = 20


@pytest.fixture
def tables(transactional_db):
    with isolate_apps("django.contrib.contenttypes"):

        class Day(models.Model):  # noqa: DJ008
            class Meta:
                app_label = "contenttypes"

        class Loose(models.Model):  # noqa: DJ008
            place = models.IntegerField()

            class Meta:
                app_label = "contenttypes"

        class Strict(models.Model):  # noqa: DJ008
            place = models.IntegerField()

            class Meta:
                app_label = "contenttypes"
                constraints = [models.UniqueConstraint(fields=["place"], name="kit_one_per_place")]

    with connection.schema_editor() as editor:
        for model in (Day, Loose, Strict):
            editor.create_model(model)
    yield Day, Loose, Strict
    with connection.schema_editor() as editor:
        for model in (Day, Loose, Strict):
            editor.delete_model(model)


def winners(way: Callable[[int, Barrier], bool]) -> list[int]:
    def one(place: int, both: Barrier) -> bool:
        try:
            return way(place, both)
        finally:
            connection.close()

    counts = []
    with ThreadPoolExecutor(2) as people:
        for place in range(TIMES):
            both = Barrier(2, timeout=10)
            counts.append(sum(person.result() for person in [people.submit(one, place, both) for _ in range(2)]))
    return counts


def test_the_database_is_the_planned_version(db):
    connection.ensure_connection()
    assert connection.pg_version // 10000 == int(VERSION.split(".")[0])


def test_looking_first_is_not_enough(tables):
    _, loose, _ = tables

    def look_then_write(place: int, both: Barrier) -> bool:
        with transaction.atomic():
            if loose.objects.filter(place=place).exists():
                return False
            both.wait()
            loose.objects.create(place=place)
            return True

    assert winners(look_then_write) == [2] * TIMES, "both saw a free place, and both got it"


def test_the_database_forbids_it(tables):
    _, _, strict = tables

    def write(place: int, both: Barrier) -> bool:
        both.wait()
        with transaction.atomic():
            try:
                with transaction.atomic():  # its own: after a refused save nothing more may run in the same one
                    strict.objects.create(place=place)
            except IntegrityError:
                return not strict.objects.filter(place=place).exists()
            return True

    assert winners(write) == [1] * TIMES


def test_the_second_one_waits_for_the_first(tables):
    day, loose, _ = tables
    day.objects.create(pk=1)

    def lock_then_look(place: int, both: Barrier) -> bool:
        both.wait()
        with transaction.atomic():
            day.objects.select_for_update().get(pk=1)
            if loose.objects.filter(place=place).exists():
                return False
            loose.objects.create(place=place)
            return True

    assert winners(lock_then_look) == [1] * TIMES
