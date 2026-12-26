from ninja import NinjaAPI

from PARTNAME.core import errors
from PARTNAME.endpoints import health

api = NinjaAPI(title="PARTNAME", version="1.0.0")
errors.install(api)
api.add_router("", health.router)
