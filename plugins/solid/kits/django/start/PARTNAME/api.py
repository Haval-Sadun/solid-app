from django.conf import settings
from ninja import NinjaAPI

from PARTNAME.core import errors
from PARTNAME.endpoints import health

# The list of all calls is only for developing.
api = NinjaAPI(title="PARTNAME", version="1.0.0", docs_url="/docs" if settings.DEBUG else None, openapi_url="/openapi.json" if settings.DEBUG else None)
errors.install(api)
api.add_router("", health.router)
