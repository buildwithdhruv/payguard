FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH=/app/src

WORKDIR /app

COPY pyproject.toml uv.lock* ./
RUN pip install --no-cache-dir fastapi uvicorn sqlalchemy psycopg2-binary

COPY src ./src

EXPOSE 8000

CMD ["uvicorn", "payguard.main:app", "--host", "0.0.0.0", "--port", "8000"]