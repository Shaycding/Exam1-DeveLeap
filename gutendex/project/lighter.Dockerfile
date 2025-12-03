# ---------- Builder stage: install dependencies (with build tools) ----------
FROM python:3.9-slim AS builder

# Install system deps needed ONLY to build wheels (not needed at runtime)
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install Python deps into a virtualenv
COPY requirements.txt .
RUN python -m venv /venv \
 && /venv/bin/pip install --no-cache-dir -r requirements.txt


# ---------- Runtime stage: slim image with just what we need ----------
FROM python:3.9-slim

# Python env
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Runtime system deps (no compilers, only what app actually needs)
RUN apt-get update && apt-get install -y \
    libpq5 \
    netcat-traditional \
    rsync \
    bzip2 \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the pre-built virtualenv from builder
COPY --from=builder /venv /venv
ENV PATH="/venv/bin:$PATH"

# Copy project source
COPY . /app

# Entry script
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

CMD ["/entrypoint.sh"]

