from django.http import HttpRequest
from ninja import Router

router = Router(tags=["system"])


@router.get("/health")
def health(request: HttpRequest) -> dict[str, str]:
    """The host asks here whether the server is alive."""
    return {"status": "ok"}
