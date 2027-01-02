"""Is the product alive, seen from inside its container? It asks like Caddy does, else Django answers 400 or 301."""

import http.client
import os
import sys

link = http.client.HTTPConnection("127.0.0.1", 8000, timeout=6)
try:
    link.request("GET", "/api/health", headers={"Host": os.environ.get("ALLOWED_HOSTS", "").split(",")[0].strip(), "X-Forwarded-Proto": "https"})
    sys.exit(link.getresponse().status != 200)
except OSError:
    sys.exit(1)
