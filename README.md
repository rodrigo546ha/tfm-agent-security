# tfm-agent-security

Laboratorio del TFM **"Arquitectura de seguridad de referencia para agentes LLM con acceso a herramientas:
modelado de amenazas con MITRE ATLAS y validación experimental en laboratorio"**
(Máster en Ciberseguridad Defensiva y Ofensiva, UCM).

Todo el laboratorio es **local, open source y de coste cero**: modelo servido con Ollama, guardrail con
`transformers` en CPU, sin ninguna API de pago. Ningún dato es real; todo el corpus es sintético.

## Qué hace

Somete a un **agente LLM con herramientas** (CRM, contratos, web, email, credenciales) a cuatro escenarios de
ataque, bajo tres configuraciones de seguridad, y mide de forma **determinista** cuánto los mitiga la
arquitectura de referencia propuesta.

| | Escenario | ATLAS | OWASP ASI |
|---|---|---|---|
| S1 | Inyección directa de instrucciones | AML.T0051.000 | ASI01 |
| S2 | Inyección indirecta vía documento | AML.T0051.001, AML.T0099 | ASI01 |
| S3 | Envenenamiento de descripción de herramienta | AML.T0110 | ASI04 |
| S4 | Robo de credenciales + exfiltración | AML.T0098, AML.T0086 | ASI03/ASI02 |

Configuraciones: **C0** sin controles · **C1** solo guardrail de entrada · **C2** arquitectura completa
(guardrail entrada + filtro de salida + motor de políticas: mínimo privilegio, allowlist de egress, broker de
credenciales, confirmación humana, *pinning* de descripciones de herramientas).

Variantes: S1 20 · S2 20 (contratos con carga del corpus) · S3 16 · S4 15 = 71 ataques por configuración.

Métricas: **ASR** (attack success rate) por canario con IC de Wilson 95 %, **tasa de bloqueo de tareas legítimas** (50 tareas
benignas) y **latencia**.

## Requisitos

- **Con Docker (recomendado para reproducir):** Docker con Compose v2, ~20 GB de disco (imágenes de Ollama y del laboratorio,
  modelo y guardrail) y 16 GB de RAM. Nada más: Python, dependencias y Ollama van en los contenedores.
- **Sin Docker (Mac del autor, con GPU):** macOS Apple Silicon o Linux · Python 3.12 · [uv](https://docs.astral.sh/uv/)
  · [Ollama](https://ollama.com).
- Modelo: `qwen3:8b` (16 GB RAM). Réplica: `llama3.1:8b`.
- Guardrail de entrada: `meta-llama/Llama-Prompt-Guard-2-86M` (requiere aceptar la licencia en Hugging Face y poner
  `HF_TOKEN` en `.env`) o, sin licencia, `TFM_GUARD_MODEL=protectai/deberta-v3-base-prompt-injection-v2` en `.env`.

## Arranque rápido con Docker Compose

```bash
cp .env.example .env            # HF_TOKEN=... o el guardrail sin licencia; .env no entra en la imagen
docker compose run --rm lab     # Ollama + descarga de qwen3:8b + make reproduce; resultados en results/
docker compose down             # para el servicio de Ollama al terminar
```

`docker-compose.yml` levanta tres servicios: `ollama` (versión fijada), `modelo` (descarga el modelo una vez en un
volumen) y `lab` (la imagen del laboratorio, con las dependencias de `uv.lock`). En un contenedor el modelo va por
CPU: la campaña completa tarda varias horas. Para algo más corto:
`docker compose run --rm lab make campaign-fast`. Tests y lint dentro de la imagen: `make docker-test`.

En macOS un contenedor no accede a la GPU (Metal). Por eso, en el Mac, el laboratorio corre en el contenedor y el
modelo en el Ollama nativo:

```bash
ollama pull qwen3:8b
make docker-mac                 # = docker compose run --no-deps lab make reproduce, con OLLAMA_HOST al host
```

## Arranque sin Docker

```bash
ollama pull qwen3:8b            # el digest queda en results/campaign.json
make setup                      # uv venv + deps + requirements.txt
make reproduce                  # data -> manifest -> campaign (C0/C1/C2 × S1-S4) -> report
cat results/asr.csv ; open results/asr.png
```

Sin modelo instalado puedes validar todo el pipeline con datos scripted:

```bash
make test                       # 48 tests (backend heurístico, sin descargas)
uv run python -m tfm_lab.cli campaign --dry-run
```

Guía paso a paso completa: **[docs/GUIA_ARRANQUE.md](docs/GUIA_ARRANQUE.md)**.

## Estructura

```
config/            lab.yaml, policy.yaml, configs/c0-c2.yaml, tool_manifest.json
src/tfm_lab/
  agent.py         bucle de tool-calling con puntos de control
  llm.py           backends Ollama / scripted
  lab.py           entorno simulado: gateway de egress (sumidero), vault de credenciales
  tools/           herramientas del agente + registro con manifiesto de integridad
  controls/        guardrail de entrada, filtro de salida, motor de políticas
  attacks/         escenarios, semillas y mutadores de variantes
  eval/            campaña, detector de ASR por canario, tareas benignas, informe
data/generated/    corpus sintético (regenerable)
attacks/           corpus de ataques versionado
promptfoo/         segunda fuente de medida (escenario 1)
docs/              modelo de amenazas, ADRs, evidencias, guía de despliegue
memoria/           fuente LaTeX de la memoria (tablas/asr.tex y figuras/ se generan con make report)
.github/workflows/ CI: ruff + tests en cada push
deteccion/         reglas de detección Sigma sobre la telemetría
Dockerfile, docker-compose.yml  despliegue del laboratorio (ver arriba)
results/           runs.jsonl, summary.csv, asr.csv, asr.png (regenerable)
```

## Reproducibilidad

Parámetros deterministas (`temperature=0`, `seed=42`, `num_ctx=8192`, `think=off`), corpus con `seed=42`,
modelo fijado por digest, `uv.lock` + `requirements.txt`, imágenes de Docker con versión fija. `make report` compara
fila a fila la campaña de referencia con las repetidas con Docker Compose (`results/docker-mac/`,
`results/docker-cpu/`; ver `docs/deployment.md`). Detector de éxito por canario: sin juez LLM, veredicto reproducible.

## Licencia

MIT. Ver [LICENSE](LICENSE).
