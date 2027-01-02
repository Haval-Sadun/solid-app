"""PostgreSQL for this computer: python database.py [start | stop | status]. Kit file, replaced by updates.

Nothing to install: the ready-made files come once from Maven Central (github.com/zonkyio/embedded-postgres-binaries), are compared with the sums below,
and lie in ~/.cache/solid for all projects. The data of this project lies in .database/. A PostgreSQL that runs already at the address in .env is used as it is.
Only for building and testing; online, the host's own PostgreSQL runs."""

import hashlib
import io
import os
import platform
import shutil
import socket
import subprocess  # noqa: S404
import sys
import tarfile
import tempfile
import time
import urllib.request
import zipfile
from pathlib import Path

VERSION = "18.7.0"  # the one place that says which PostgreSQL this product uses, here and online
SUMS = {
    "windows-amd64": "789d0261833f6c1fc9ea9e0a882ba5ef5d49366144516a44ed6fd7461d08c3f8",
    "darwin-arm64v8": "42b3812af4fd991ba3b06378590069b082a5912c77ee35b54b25800fcfc52af1",
    "darwin-amd64": "b30057b89dcf6d9c45b22d1f9acddd1a0c8999193d00e7fad8058b6863c6620b",
    "linux-amd64": "10a1954a80519c634b59a9c452c3a4c5ea24c409fa0a65ba28b76f36157edecc",
    "linux-arm64v8": "762b7e43792918748e1e19c027f3ea2b294e8574c58a110faeef0e239affac0f",
}
HERE = Path(__file__).resolve().parent
DATA = HERE / ".database"
LOG = HERE / ".database.log"


def setting(name: str) -> str:
    return os.environ[f"DATABASE_{name}"]


def answers() -> bool:
    try:
        with socket.create_connection((setting("HOST"), int(setting("PORT"))), timeout=1):
            return True
    except OSError:
        return False


def free_port() -> int:
    with socket.socket() as place:
        place.bind(("localhost", 0))
        return place.getsockname()[1]


def programs() -> Path:
    machine = "arm64v8" if platform.machine().lower() in ("arm64", "aarch64") else "amd64"
    system = f"{platform.system().lower()}-{'amd64' if os.name == 'nt' else machine}"
    folder = Path.home() / ".cache" / "solid" / f"postgresql-{VERSION}-{system}"
    if folder.exists():
        return folder / "bin"
    if system not in SUMS:
        sys.exit(f"No ready-made PostgreSQL for {system}. Install PostgreSQL {VERSION.split('.')[0]} yourself and write its address into .env (DATABASE_…).")
    name = f"embedded-postgres-binaries-{system}"
    sys.stdout.write(f"PostgreSQL {VERSION} is fetched once for this computer …\n")
    with urllib.request.urlopen(f"https://repo1.maven.org/maven2/io/zonky/test/postgres/{name}/{VERSION}/{name}-{VERSION}.jar", timeout=60) as answer:  # noqa: S310
        packed = answer.read()
    if hashlib.sha256(packed).hexdigest() != SUMS[system]:
        sys.exit("The files of PostgreSQL are not the expected ones. Nothing was unpacked.")
    folder.parent.mkdir(parents=True, exist_ok=True)
    unpacked = Path(tempfile.mkdtemp(dir=folder.parent))
    with zipfile.ZipFile(io.BytesIO(packed)) as jar:
        inner = next(entry for entry in jar.namelist() if entry.endswith(".txz"))
        with tarfile.open(fileobj=io.BytesIO(jar.read(inner)), mode="r:xz") as files:
            files.extractall(unpacked, filter="data")
    try:
        unpacked.rename(folder)  # only a complete folder gets the name
    except OSError:  # another project was faster
        shutil.rmtree(unpacked)
    return folder / "bin"


def run(program: str, *words: str) -> int:
    with LOG.open("a") as log:  # a file, no pipe: the database goes on running and would hold a pipe open
        return subprocess.run([programs() / program, *words], stdin=subprocess.DEVNULL, stdout=log, stderr=log, check=False).returncode  # noqa: S603


def start() -> None:
    """Does nothing when the database answers already, or lies on another computer."""
    if answers() or setting("HOST") != "localhost":
        return
    if not (DATA / "PG_VERSION").exists():
        with tempfile.TemporaryDirectory() as place:
            password = Path(place) / "password"
            password.write_text(setting("PASSWORD"), "utf8")
            words = ["--encoding=UTF8", "--locale-provider=icu", "--icu-locale=und", "--locale=C", "--auth=scram-sha-256", f"--pwfile={password}"]
            if run("initdb", "-D", str(DATA), "-U", setting("USER"), *words):
                shutil.rmtree(DATA, ignore_errors=True)
                sys.exit(f"PostgreSQL could not be set up: {LOG.name}")
    # No data of the product in the log.
    options = f"-p {setting('PORT')} -c listen_addresses=localhost -c unix_socket_directories= -c synchronous_commit=off"
    options += " -c log_min_messages=fatal -c log_min_error_statement=panic"
    if run("pg_ctl", "-D", str(DATA), "-o", options, "-w", "-t", "60", "start") and not answers():
        sys.exit(f"PostgreSQL does not start: {LOG.name}")
    make()


def make() -> None:
    import psycopg
    from psycopg import sql

    address = {"host": setting("HOST"), "port": setting("PORT"), "user": setting("USER"), "password": setting("PASSWORD")}
    for _ in range(30):
        try:
            with psycopg.connect(**address, dbname="postgres", autocommit=True) as link:
                if not link.execute("SELECT 1 FROM pg_database WHERE datname = %s", [setting("NAME")]).fetchone():
                    link.execute(sql.SQL("CREATE DATABASE {}").format(sql.Identifier(setting("NAME"))))
            return
        except psycopg.OperationalError as error:
            if "password" in str(error):
                sys.exit("The password in .env is not the one the database was set up with (.database/)")
            time.sleep(0.5)
    sys.exit(f"PostgreSQL does not answer: {LOG.name}")


def stop() -> None:
    if (DATA / "postmaster.pid").exists():
        run("pg_ctl", "-D", str(DATA), "-m", "fast", "-w", "stop")


if __name__ == "__main__":
    sys.path.insert(0, str(HERE))
    from importlib import import_module

    import_module(f"{next(HERE.glob('*_api/settings.py')).parent.name}.settings")  # the one reader of .env
    wish = sys.argv[1] if len(sys.argv) > 1 else "start"
    if wish == "stop":
        stop()
    elif wish == "start":
        start()
    sys.stdout.write(f"PostgreSQL {'answers' if answers() else 'is off'} at {setting('HOST')}:{setting('PORT')}\n")
