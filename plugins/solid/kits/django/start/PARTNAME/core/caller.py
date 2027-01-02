"""Where a call really comes from, for every limit in the product the same."""

from ipaddress import ip_address

from django.http import HttpRequest
from ninja.throttling import BaseThrottle


class _Caller(BaseThrottle):
    def allow_request(self, request: HttpRequest) -> bool:
        return True


def caller_address(request: HttpRequest) -> str:
    """The address by NUM_PROXIES; what is no address falls back to the one the connection has."""
    address = str(_Caller().get_ident(request)).strip()
    try:
        return str(ip_address(address))
    except ValueError:
        return request.META["REMOTE_ADDR"]
