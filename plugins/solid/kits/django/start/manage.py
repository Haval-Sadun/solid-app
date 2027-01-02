import os
import sys

if __name__ == "__main__":
    os.environ.setdefault("DJANGO_SETTINGS_MODULE", "PARTNAME_api.settings")
    from django.conf import settings
    from django.core.management import execute_from_command_line

    import database

    if settings.DATABASES:  # asking reads .env
        database.start()  # only on this computer, and only if it is off
    execute_from_command_line(sys.argv)
