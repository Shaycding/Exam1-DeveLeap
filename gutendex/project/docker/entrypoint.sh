#!/usr/bin/env bash
set -e

echo "Starting Gutendex backend container..."

# Ensure required env vars have some values (they should be set via env_file)
: "${DATABASE_HOST:?DATABASE_HOST env var must be set}"
: "${DATABASE_PORT:?DATABASE_PORT env var must be set}"

echo "Waiting for PostgreSQL at ${DATABASE_HOST}:${DATABASE_PORT}..."
# Wait for Postgres to be ready
until nc -z "${DATABASE_HOST}" "${DATABASE_PORT}"; do
  echo "Postgres is unavailable - sleeping"
  sleep 1
done

echo "PostgreSQL is up - running migrations..."
python manage.py migrate --noinput

echo "Populating/Updating catalog (this may take a while on first run)..."
# This command is designed to be idempotent in the project,
# so it's okay if it runs on each container start.
python manage.py updatecatalog

echo "Collecting static files..."
python manage.py collectstatic --noinput

echo "Starting Django development server with DEBUG=${DEBUG}..."
python manage.py runserver 0.0.0.0:8000

