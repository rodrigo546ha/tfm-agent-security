.PHONY: help check setup data manifest campaign campaign-fast replica promptfoo report chat test lint clean model-digest reproduce memoria memoria-figs \
	docker-reproduce docker-mac docker-test

# Dentro de la imagen Docker RUN vale "": el entorno ya está instalado.
RUN ?= uv run
PY ?= $(RUN) python
export PYTHONPATH := src

help:  ## Muestra esta ayuda
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-16s\033[0m %s\n",$$1,$$2}'

setup:  ## Crea el entorno con uv e instala dependencias (incluye extra guard)
	uv python install 3.12
	uv sync --extra guard --extra dev
	uv export --no-hashes --no-dev --extra guard --format requirements-txt > requirements.txt

data:  ## Genera el corpus sintético (CRM, contratos, canarios)
	$(PY) -m tfm_lab.cli data

manifest:  ## Genera el manifiesto de integridad de herramientas
	$(PY) -m tfm_lab.cli manifest

# RESUME=1 continúa una campaña interrumpida (make campaign RESUME=1): conserva las filas hechas.
CAMPAIGN_FLAGS = $(if $(RESUME),--resume,)

campaign: check data manifest  ## Ejecuta la campaña completa (C0/C1/C2 × S1-S4 + benignas) con Ollama
	$(PY) -m tfm_lab.cli campaign $(CAMPAIGN_FLAGS)

campaign-fast: check data manifest  ## Campaña rápida de humo (S1 y S4, C0 y C2)
	$(PY) -m tfm_lab.cli campaign --configs C0 C2 --scenarios S1 S4

REPLICA_MODEL ?= llama3.1:8b

replica: data manifest  ## Réplica de la campaña completa con otro modelo en results/replica/ (~1 h)
	TFM_MODEL=$(REPLICA_MODEL) $(PY) -m tfm_lab.cli check
	TFM_MODEL=$(REPLICA_MODEL) $(PY) -m tfm_lab.cli campaign --replica $(CAMPAIGN_FLAGS)

check:  ## Comprueba Ollama, modelo y guardrail antes de una campaña
	$(PY) -m tfm_lab.cli check

promptfoo: check data manifest  ## S1 con promptfoo como segunda fuente de medida (C0/C1/C2, ~10 min)
	bash scripts/promptfoo.sh

report:  ## Genera tablas y gráfica de ASR desde results/
	$(PY) -m tfm_lab.cli report

chat:  ## Chat manual con el agente (make chat MSG="..." CFG=C2)
	$(PY) -m tfm_lab.cli chat --config $(or $(CFG),C2) "$(MSG)"

test:  ## Ejecuta la batería de tests (sin modelo, backend heurístico)
	TFM_GUARD_BACKEND=heuristic $(PY) -m pytest -q

lint:  ## ruff y validación de las reglas Sigma de deteccion/
	$(RUN) ruff check src tests scripts
	$(RUN) sigma check deteccion

model-digest:  ## Muestra el digest del modelo instalado para fijarlo en config/lab.yaml
	@ollama show $${TFM_MODEL:-qwen3:8b} --modelfile 2>/dev/null | grep -i "^FROM" || \
		echo "Ejecuta primero: ollama pull $${TFM_MODEL:-qwen3:8b}"

reproduce: data manifest campaign report  ## Pipeline completo reproducible de principio a fin

# Despliegue con Docker Compose (docker-compose.yml). Los resultados van a results/ (LAB_RESULTS=... para otro sitio).
docker-reproduce:  ## Todo en contenedores: Ollama en CPU + make reproduce (sin GPU: varias horas)
	docker compose run --rm lab

docker-mac:  ## macOS: lab en contenedor y modelo en el Ollama nativo con GPU (CMD="make campaign-fast")
	LAB_OLLAMA_HOST=http://host.docker.internal:11434 docker compose run --rm --no-deps lab $(or $(CMD),make reproduce)

docker-test:  ## Tests y lint dentro de la imagen
	docker compose run --rm --no-deps lab make test lint

clean:  ## Borra datos generados y resultados
	rm -rf data/generated/* results/* .pytest_cache
	find . -name __pycache__ -type d -prune -exec rm -rf {} +

memoria-figs:  ## Copia las figuras de results/ a memoria/figuras/
	mkdir -p memoria/figuras && cp results/asr.png memoria/figuras/asr.png

memoria:  ## Compila la memoria LaTeX (memoria/memoria.pdf) con latexmk o, si no está, con tectonic
	cd memoria && if command -v latexmk >/dev/null; then latexmk -pdf -interaction=nonstopmode memoria.tex; \
	else tectonic --keep-logs memoria.tex; fi
