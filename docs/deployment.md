# Guía de despliegue y reproducibilidad

## Con Docker Compose (despliegue de referencia)
1. Docker con Compose v2. `cp .env.example .env` y pon `HF_TOKEN` (Llama Prompt Guard 2, con su licencia aceptada en
   Hugging Face) o `TFM_GUARD_MODEL=protectai/deberta-v3-base-prompt-injection-v2` (sin licencia).
2. `docker compose run --rm lab`: arranca `ollama` (imagen con versión fija), `modelo` descarga `qwen3:8b` en un
   volumen y `lab` ejecuta `make reproduce`. Resultados en `results/` (otra carpeta con `LAB_RESULTS=...`).
3. `docker compose down` al terminar. `docker compose down -v` borra también el modelo y la caché del guardrail.

Sin GPU la campaña completa tarda varias horas; `docker compose run --rm lab make campaign-fast` es la de humo.
`make docker-test` pasa tests y lint dentro de la imagen.

## En el Mac (campañas de la memoria)
En macOS un contenedor no accede a la GPU (Metal), así que el modelo se sirve con Ollama nativo:
1. `ollama pull qwen3:8b`.
2. `make docker-mac`: el contenedor `lab` usa el Ollama del host (`host.docker.internal`). Sin Docker:
   `make setup && make reproduce`.

## Comprobación de que el despliegue no cambia los resultados
La campaña de referencia (`results/`) se repite con los dos modos de Compose:
- `LAB_RESULTS=./results/docker-mac make docker-mac CMD="make campaign"` (laboratorio en contenedor, GPU del host).
- `LAB_RESULTS=./results/docker-cpu docker compose run --rm lab make campaign` (todo en contenedores, CPU).
  Si se interrumpe, `make campaign RESUME=1` en el mismo directorio continúa sin repetir las filas hechas
  (reconstruye antes la imagen si el código ha cambiado: `docker compose build lab`).

`make report` compara fila a fila veredicto de ataque, tarea legítima y herramientas llamadas, y genera
`memoria/tablas/despliegue.tex` (anexo A). La latencia no se compara: depende de la máquina.

## Checklist de entrega (tutores)
- [ ] Repo público accesible, `docker compose run --rm lab` funciona desde cero.
- [ ] `results/asr.png` y `results/asr.csv` regenerados.
- [ ] Vídeo <5 min, MP4/MKV <50 MB.
- [ ] Memoria <= 20 caras (sin portada/índice).
