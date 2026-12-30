FROM python:3.12-slim-bookworm@sha256:632b142d1919e68b62ff253ce73cec78dc0ea7ae7809f096f50e36311ac3d0b2
COPY --from=ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 /uv /usr/local/bin/uv

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_PYTHON_DOWNLOADS=never \
    PATH="/app/.venv/bin:${PATH}"

RUN useradd --create-home spindle && mkdir /app && chown spindle /app
WORKDIR /app
USER spindle
COPY --chown=spindle pyproject.toml uv.lock .python-version LICENSE ./
RUN uv sync --locked --no-cache
COPY --chown=spindle manage.py .
COPY --chown=spindle spindle/ spindle/
COPY --chown=spindle scripts/ scripts/
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
