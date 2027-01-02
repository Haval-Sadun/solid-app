# The server part as one image. Built on the server by deploy/release.sh. Kit file, replaced by updates.
FROM python:3.14.11-slim-trixie@sha256:6d1ef73b35eb9aa9e2e268517bc82e2e8ec7a74dbac397b46c70b020331084d0
ENV PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
COPY requirements.lock ./
RUN pip install --no-cache-dir --disable-pip-version-check --root-user-action=ignore -r requirements.lock
COPY . .
# Throwaway values, only for this one command: nothing of them stays in the image.
RUN SECRET_KEY=only-while-building DATABASE_NAME=x DATABASE_USER=x DATABASE_PASSWORD=x DATABASE_HOST=x DATABASE_PORT=1 python manage.py collectstatic --noinput
USER 10001:10001
CMD ["sh", "deploy/start.sh"]
