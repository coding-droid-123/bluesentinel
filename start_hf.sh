#!/usr/bin/env bash
set -e

# Start Ocean Depth microservice locally on port 8001
(
  cd /app/ocean_depth_service
  exec uvicorn main:app --host 127.0.0.1 --port 8001
) &

# Start Main FastAPI backend on Hugging Face Spaces port (default 7860)
cd /app/backend
exec uvicorn main:app --host 0.0.0.0 --port "${PORT:-7860}"

