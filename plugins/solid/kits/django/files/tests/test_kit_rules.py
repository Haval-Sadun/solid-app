"""The project rules a machine can check. Each rule is also shown a bad example, so it can never pass by accident. Kit file, replaced by updates."""

import ast
import re
from importlib import import_module
from pathlib import Path

import pytest
from django.apps import apps
from django.contrib import admin
from django.db.models import CASCADE, ForeignKey

from tests.project_rules import ACCEPTED, PUBLIC

ROOT = Path(__file__).resolve().parent.parent
PRODUCT = next(folder.name for folder in ROOT.iterdir() if (folder / "api.py").exists())
MAY_USE = {
    "models": {"models"},
    "schemas": {"schemas"},
    "core": {"core", "models"},
    "services": {"core", "models", "services"},
    "endpoints": {"core", "schemas", "services", "endpoints"},
}


def layer_errors(layer: str, source: str) -> list[str]:
    used = {match for match in re.findall(rf"(?:from|import) {PRODUCT}\.(\w+)", source)} | set(re.findall(rf"from {PRODUCT} import (\w+)", source))
    return [f"{layer} must not use {target}" for target in sorted(used) if target in MAY_USE and target not in MAY_USE[layer]]


def money_errors(source: str) -> list[str]:
    return [
        f"line {node.lineno}: money and amounts are Decimal, not float" for node in ast.walk(ast.parse(source)) if isinstance(node, ast.Attribute) and node.attr == "FloatField"
    ]


def operations() -> list[tuple[str, object]]:
    api = import_module(f"{PRODUCT}.api").api
    found = []
    for prefix, router in api._routers:
        for path, view in router.path_operations.items():
            for operation in view.operations:
                for method in operation.methods:
                    found.append((f"{method} /api{re.sub('/+', '/', f'/{prefix}/{path}')}", operation))
    return found


def test_rule_layers():
    assert layer_errors("endpoints", f"from {PRODUCT}.models import Booking") == ["endpoints must not use models"]
    assert layer_errors("services", f"from {PRODUCT}.schemas.booking import BookingIn") == ["services must not use schemas"]
    wrong = [
        f"{file.relative_to(ROOT).as_posix()}: {error}"
        for layer in MAY_USE
        for file in (ROOT / PRODUCT / layer).rglob("*.py")
        for error in layer_errors(layer, file.read_text("utf8"))
        if f"layers {file.relative_to(ROOT).as_posix()}" not in ACCEPTED
    ]
    assert wrong == []


def test_rule_money_is_exact():
    assert money_errors("price = models.FloatField()") != []
    assert [f"{file.name}: {error}" for file in (ROOT / PRODUCT / "models").rglob("*.py") for error in money_errors(file.read_text("utf8"))] == []


def test_rule_every_call_is_protected_or_public_on_purpose():
    unprotected = [name for name, operation in operations() if not operation.auth_callbacks and name not in PUBLIC]
    assert unprotected == [], "give it auth=…, or a line in tests/project_rules.py PUBLIC with the reason"
    assert [name for name in PUBLIC if name not in dict(operations())] == [], "these public calls do not exist any more"


def test_rule_every_public_write_is_limited():
    assert [name for name, operation in operations() if not name.startswith("GET") and name in PUBLIC and not operation.throttle_objects] == [], (
        "a public call that writes needs throttle=…"
    )


def test_rule_every_call_stands_in_the_plan():
    plan = "\n".join(file.read_text("utf8") for file in [ROOT.parent / "PLAN.md", *(ROOT.parent / "plan").glob("*.md")] if file.exists())
    assert [name for name, _ in operations() if name != "GET /api/health" and name not in plan] == [], "write it into PLAN.md section 4, exactly like this"


def test_rule_the_owner_can_see_every_model():
    hidden = [model.__name__ for model in apps.get_app_config(PRODUCT).get_models() if model not in admin.site._registry and f"admin {model.__name__}" not in ACCEPTED]
    assert hidden == [], "register it in admin.py"


def test_rule_deleting_never_takes_other_data_along_by_accident():
    cascading = [
        f"{model.__name__}.{field.name}"
        for model in apps.get_app_config(PRODUCT).get_models()
        for field in model._meta.get_fields()
        if isinstance(field, ForeignKey) and field.remote_field.on_delete is CASCADE and f"cascade {model.__name__}.{field.name}" not in ACCEPTED
    ]
    assert cascading == [], "use PROTECT, or an accepted line in tests/project_rules.py"


@pytest.mark.django_db
def test_the_server_is_alive(client):
    assert client.get("/api/health").json() == {"status": "ok"}
