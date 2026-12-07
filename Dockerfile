FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Run as a non-root user
RUN useradd --create-home --uid 10001 appuser
WORKDIR /app
COPY app/ ./app/
USER appuser

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION} PORT=8000
EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD python -c "import os,urllib.request;urllib.request.urlopen('http://127.0.0.1:%s/health' % os.getenv('PORT','8000'), timeout=2)"

CMD ["python", "-m", "app.main"]
