FROM python:3.12-slim-bookworm
COPY --from=ghcr.io/astral-sh/uv:0.13.15 /uv /usr/local/bin/uv

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    UV_PYTHON_DOWNLOADS=never \
    PATH="/app/.venv/bin:${PATH}"

RUN useradd --create-home spindle && mkdir /app && chown spindle /app
WORKDIR /app
USER spindle
COPY --chown=spindle pyproject.toml uv.lock .python-version LICENSE ./
RUN uv sync --locked
COPY --chown=spindle manage.py .
COPY --chown=spindle spindle/ spindle/
COPY --chown=spindle scripts/ scripts/
CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
