"""What goes wrong online and can be seen here already, without Docker. Kit file, replaced by updates."""

import os
import re
import subprocess  # noqa: S404
import sys
from pathlib import Path

import pytest
from django.db import connection

from database import VERSION

ROOT = Path(__file__).resolve().parent.parent
POSTGRES = connection.vendor == "postgresql"  # an older product on SQLite goes online without these files


def test_the_same_database_here_and_online():
    assert f"image: postgres:{VERSION.rsplit('.', 1)[0]}-" in (ROOT / "compose.yml").read_text("utf8")


def test_every_image_is_fixed_by_its_sum():
    images = re.findall(r"^\s*image: (?!\$)(\S+)", (ROOT / "compose.yml").read_text("utf8"), re.M) + re.findall(r"^FROM (\S+)", (ROOT / "Dockerfile").read_text("utf8"), re.M)
    assert len(images) == 4
    assert [image for image in images if not re.search(r":[\w.-]+@sha256:[0-9a-f]{64}$", image)] == []


@pytest.mark.skipif(not POSTGRES, reason="an older product on SQLite")
def test_a_password_arrives_as_it_was_typed(tmp_path):
    word = "a$HOME #=b'c\"d ${X} \\n%"
    package = next(ROOT.glob("*_api")).name
    (tmp_path / package).mkdir()
    (tmp_path / package / "settings.py").write_text((ROOT / package / "settings.py").read_text("utf8"), "utf8")
    names = {"SECRET_KEY": "x", "DATABASE_NAME": "x", "DATABASE_USER": "x", "DATABASE_PASSWORD": word, "DATABASE_HOST": "localhost", "DATABASE_PORT": "1"}
    (tmp_path / ".env").write_text("".join(f"{key}={value}\n" for key, value in names.items()), "utf8")
    clean = {key: value for key, value in os.environ.items() if key not in names}
    code = f"import runpy; print(runpy.run_path(r'{tmp_path / package / 'settings.py'}')['DATABASES']['default']['PASSWORD'])"
    answer = subprocess.run([sys.executable, "-c", code], env=clean, cwd=tmp_path, capture_output=True, text=True, check=True)  # noqa: S603
    assert answer.stdout.rstrip("\n") == word


def test_only_program_files_go_online():
    hidden = (ROOT / ".dockerignore").read_text("utf8").split()
    assert {".env*", ".database*", "*.dump", ".git", "tests"} <= set(hidden)


def test_no_windows_line_endings_in_what_is_sent():
    git = ["git", "-c", "core.autocrlf=false", "-c", "core.eol=lf"]
    known = subprocess.run([*git, "ls-tree", "--name-only", "HEAD", "deploy/start.sh"], cwd=ROOT, capture_output=True, text=True, check=False).stdout  # noqa: S603
    if not known.strip():
        pytest.skip("not saved in git yet")
    packed = subprocess.run([*git, "archive", "--format=tar", "HEAD", "deploy"], cwd=ROOT, capture_output=True, check=True).stdout  # noqa: S603
    assert b"#!/bin/sh\n" in packed
    assert b"#!/bin/sh\r" not in packed
