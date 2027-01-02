"""python tests/ci_run.py <kit> <part> [job suffix]: in a fresh copy of a project, does the commands of kits/<kit>/ci.yml one after the other, as GitHub would in the owner's project.
What `uses:` brings (Node, Python, .NET, Java) must be there already. Started by test.yml."""
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

import yaml

kit, part, suffix = sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else ""
text = (Path(__file__).parent.parent / "plugins/solid/kits" / kit / "ci.yml").read_text(encoding="utf-8").replace("PART", part)
paths = Path(tempfile.mkstemp()[1])
env = {**os.environ, "GITHUB_PATH": paths.as_posix(), "RUNNER_TEMP": Path(tempfile.mkdtemp()).as_posix()}
failed = False
for step in yaml.safe_load(text)[part + suffix]["steps"]:
    if "uses" in step:
        for path in str(step.get("with", {}).get("path", "")).split():
            if "failed" in step["with"]["name"]:
                continue
            found = bool(list(Path().glob(path)))
            failed |= not found
            print(f"{'ok  ' if found else 'BAD '} kept: {path}", flush=True)
        continue
    begun = time.time()
    print("::group::" + step["run"].splitlines()[0], flush=True)
    code = subprocess.run([shutil.which("bash"), "-eo", "pipefail", "-c", step["run"]], cwd=step.get("working-directory", "."), env=env).returncode
    print("::endgroup::")
    print(f"{'ok  ' if code == 0 else 'BAD '} {time.time() - begun:.0f}s {step['run'].splitlines()[0]}", flush=True)
    failed |= code != 0
    env["PATH"] = os.pathsep.join([*paths.read_text().split(), env["PATH"]])
    paths.write_text("")
sys.exit(failed)
