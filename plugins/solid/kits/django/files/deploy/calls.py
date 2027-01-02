"""Does an older website or app still work with this server? python deploy/calls.py <folder with the older server part>. Kit file, replaced by updates."""

import json
import os
import subprocess  # noqa: S404
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
READ = """
import json, os
from importlib import import_module
from pathlib import Path
name = next(Path().glob("*_api")).name
os.environ["DJANGO_SETTINGS_MODULE"] = name + ".settings"
import django
django.setup()
print("CALLS" + json.dumps(import_module(name.removesuffix("_api") + ".api").api.get_openapi_schema(), default=str))
"""


def calls(folder: Path) -> dict:
    nothing = dict.fromkeys(("SECRET_KEY", "DATABASE_NAME", "DATABASE_USER", "DATABASE_PASSWORD", "DATABASE_HOST"), "x") | {"DATABASE_PORT": "1"}  # only the list of calls is read
    answer = subprocess.run([sys.executable, "-c", READ], cwd=folder, env=os.environ | nothing, capture_output=True, text=True, check=True)  # noqa: S603
    return json.loads(answer.stdout.split("CALLS", 1)[1])


def whole(schema: dict, book: dict) -> dict:
    while "$ref" in schema:
        schema = book["components"]["schemas"][schema["$ref"].rsplit("/", 1)[1]]
    return schema


def shape(body: dict, book: dict) -> dict:
    return whole(next(iter(body.get("content", {}).values()), {}).get("schema", {}), book)


def breaks(old: dict, new: dict) -> list[str]:
    found = []
    for path, ways in old["paths"].items():
        for way, before in ways.items():
            name, now = f"{way.upper()} {path}", new["paths"].get(path, {}).get(way)
            if now is None:
                found.append(f"{name} is gone")
                continue
            needed = set(shape(now.get("requestBody", {}), new).get("required", [])) | {one["name"] for one in now.get("parameters", []) if one.get("required")}
            already = set(shape(before.get("requestBody", {}), old).get("required", [])) | {one["name"] for one in before.get("parameters", []) if one.get("required")}
            found += [f"{name} now needs {field}" for field in sorted(needed - already)]
            for code, reply in before.get("responses", {}).items():
                fields = set(shape(reply, old).get("properties", {})) - set(shape(now.get("responses", {}).get(code, {}), new).get("properties", {}))
                found += [f"{name} no longer answers {field}" for field in sorted(fields)]
    return found


if __name__ == "__main__":
    sys.stdout.write("".join(f"   {line}\n" for line in breaks(calls(Path(sys.argv[1]).resolve()), calls(HERE))))
