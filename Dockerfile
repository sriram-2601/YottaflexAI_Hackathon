# ==============================================================================
# Multi-Stage Dockerfile for Single-Port Full-Stack Deployment
# 1. Builds React/Tailwind frontend into static assets
# 2. Serves unified API (/api/v1), Swagger (/docs), and UI (/) on a SINGLE PORT ($PORT)
# ==============================================================================

# Stage 1: Frontend Build
FROM node:20-alpine AS frontend-builder
WORKDIR /app/frontend

COPY frontend/package*.json ./
RUN npm install

COPY frontend/ ./
RUN npm run build

# Stage 2: Runtime Backend & Single-Port Server
FROM python:3.12-slim
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

# Copy repository source files
COPY . /app

# Embed built frontend assets for FastAPI StaticFiles mounting
COPY --from=frontend-builder /app/frontend/dist /app/frontend/dist

# Default port (Cloud hosts like Render, Railway, Koyeb inject PORT)
ENV PORT=8000
EXPOSE 8000

CMD ["sh", "-c", "python -m uvicorn backend.app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
