from django.db import connection
from django.http import HttpRequest
from ninja import Router

router = Router(tags=["system"])


@router.get("/health")
def health(request: HttpRequest) -> dict[str, str]:
    """The host asks here whether the server is alive: only with a database that answers."""
    with connection.cursor() as cursor:
        cursor.execute("SELECT 1")
    return {"status": "ok"}
