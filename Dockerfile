# ── Stage 1: Python dependencies ─────────────────────────────────────────────
FROM python:3.11-slim AS base

# Prevents Python from writing .pyc files and buffers stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# Install system packages needed by Pillow, SQLite, and general builds
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libffi-dev \
    libsqlite3-dev \
    libjpeg-dev \
    libpng-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy and install Python dependencies first (layer cache optimisation)
COPY requirements.txt .
RUN pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ── Stage 2: Application ──────────────────────────────────────────────────────
FROM base AS app

WORKDIR /app

# Copy the entire project
COPY . .

# Create directories the app writes to at runtime
RUN mkdir -p uploads instance

# Non-root user for security
RUN addgroup --system freshchef && \
    adduser  --system --ingroup freshchef freshchef && \
    chown -R freshchef:freshchef /app

USER freshchef

# Expose the port Gunicorn will listen on
EXPOSE 5051

# Healthcheck — hits the landing page
HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:5051/ || exit 1

# One worker with several threads; image results are cached in memory
CMD ["gunicorn", \
     "--bind", "0.0.0.0:5051", \
     "--workers", "1", \
     "--threads", "8", \
     "--timeout", "0", \
     "--graceful-timeout", "300", \
     "--access-logfile", "-", \
     "--error-logfile", "-", \
     "run:app"]