# Imagen del laboratorio: agente, herramientas simuladas, controles, ataques y evaluación. El modelo lo sirve
# Ollama (servicio `ollama` del compose o, en macOS, el Ollama nativo con GPU). Dependencias fijadas por uv.lock.
FROM python:3.12.13-slim-bookworm

COPY --from=ghcr.io/astral-sh/uv:0.11.19 /uv /bin/uv
RUN apt-get update && apt-get install -y --no-install-recommends make \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 lab

ENV UV_PROJECT_ENVIRONMENT=/opt/venv UV_LINK_MODE=copy UV_COMPILE_BYTECODE=1 UV_PYTHON_DOWNLOADS=never
WORKDIR /app
# Primero solo las dependencias, para que cambiar el código no repita la descarga de torch.
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --locked --extra guard --extra dev --no-install-project
COPY --chown=lab:lab . .
RUN uv sync --locked --extra guard --extra dev \
    && mkdir -p results /home/lab/.cache/huggingface && chown -R lab:lab /app /home/lab/.cache

# El Makefile antepone `$(RUN)` (uv run); dentro de la imagen el entorno ya está instalado y va vacío.
ENV PATH=/opt/venv/bin:$PATH RUN=""
USER lab
CMD ["make", "reproduce"]
