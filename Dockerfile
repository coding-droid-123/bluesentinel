FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=7860 \
    DEPTH_SERVICE_URL=http://127.0.0.1:8001

# System libraries required by OpenCV, ONNX Runtime, and Rasterio
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0 \
    libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Create non-root user as recommended by Hugging Face Spaces
RUN useradd -m -u 1000 user
WORKDIR /app

# Install Python dependencies for both services
COPY backend/requirements.txt /app/backend/requirements.txt
COPY ocean_depth_service/requirements.txt /app/ocean_depth_service/requirements.txt

RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r /app/backend/requirements.txt && \
    pip install --no-cache-dir -r /app/ocean_depth_service/requirements.txt && \
    pip install --no-cache-dir onnxruntime aiosqlite

# Copy application code and model weights
COPY backend /app/backend
COPY ocean_depth_service /app/ocean_depth_service
COPY start_hf.sh /app/start_hf.sh

RUN sed -i 's/\r$//' /app/start_hf.sh && \
    chmod +x /app/start_hf.sh && \
    mkdir -p /app/backend/uploads/incidents && \
    chown -R user:user /app

USER user

EXPOSE 7860

CMD ["/app/start_hf.sh"]

