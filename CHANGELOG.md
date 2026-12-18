# Registro de cambios y horas

Formato: cada entrada es una sesión de trabajo. `[Xh]` = horas de Rodrigo en esa sesión.
Sirve como bitácora de reproducibilidad y como control de las 45-60 h comprometidas.

Las horas desde el 31 oct son estimaciones a partir de la actividad registrada en la sesión de Claude Code
(intervalos sin más de 20 min de inactividad); las campañas desatendidas no cuentan. Las de septiembre se
estiman a partir de las horas de los commits. Acumulado estimado: ~19,5 h.

## [No publicado]
### 2026-12-17 — Revisión de redacción de la memoria [~0,5h]
- Cifras contrastadas con las tablas generadas. Términos internos definidos en su primera aparición, R1-R3
  nombradas en el capítulo 9, nomenclatura de variantes en el anexo B y nombre completo del tutor. Sigue en 21
  páginas. Portada con los dos apellidos y el curso 2026-2027. Pendiente del autor: párrafo de
  motivación.
### 2026-12-01 — Resumen e índice en páginas propias, letra de 10 pt [~0,5h]
- El resumen va solo en la pág. 2 y el índice entero en la 3 (`tocloft`, con cabecera y números como el cuerpo).
  Letra de 10 pt y márgenes de nuevo a 2,4 cm: el PDF baja a 21 páginas y el resumen cuenta dentro de las 20 caras.
### 2026-11-23 — Memoria contrastada con la guía del TFM [~1h]
- Guía leída entera: encaja la opción 2 y las normas de entrega. Bibliografía impresa en media cara con
  `unsrt-breve.bst` (iniciales, "et al.", sin URL; `url` y `urldate` siguen en el `.bib`).
- Capítulo 9: medidas organizativas (política de uso, clasificación de la información, identidades del agente,
  formación y respuesta ante alertas). O4 y resumen actualizados. Sigue en 20 caras.
### 2026-11-22 — Memoria en 20 caras con bibliografía y anexos [~1h]
- Cuerpo, bibliografía y anexos en 20 caras (págs. 4-23): márgenes de 2 cm, bibliografía a dos columnas con
  natbib y fechas de consulta abreviadas, anexos en letra pequeña con tablas que se parten entre páginas
  (`anexos.py`), tabla del repositorio en prosa, reglas Sigma a dos columnas y texto del anexo C más corto.
### 2026-11-21/22 — Campaña completa con Compose en CPU y campaña reanudable [~1,5h]
- Campaña completa en contenedores con Ollama en CPU (29 h, desatendida, sin errores) en `results/docker-cpu/`. No
  coincide fila a fila con la GPU, pero mantiene el orden C0 > C1 > C2, los éxitos residuales de C2 y 0 bloqueos de
  tareas legítimas. `tablas/despliegue.tex` añade los éxitos de cada despliegue; anexo A y capítulo 5 lo explican.
- El servicio `modelo` de Compose solo descarga si falta (el registro de Ollama dio 503 y tumbaba el despliegue).
- `make campaign RESUME=1`: continúa una campaña interrumpida sin repetir filas; se niega si cambia el modelo o la
  configuración. 48 tests.
### 2026-11-06/08 — Despliegue con Docker Compose, corpus con fecha fija y campañas repetidas [~3h]
- Correo del tutor sobre la propuesta: Docker/Compose, 20 caras y anexos. `docker-compose.yml` con `ollama`,
  `modelo` y `lab`; `Dockerfile` con versiones fijadas, usuario sin root y sin secretos (`.dockerignore`, token por
  `env_file`); `make docker-reproduce`, `docker-mac` y `docker-test`. torch del índice CPU en Linux (sin CUDA);
  `uv.lock` y `requirements.txt` regenerados, entorno de macOS sin cambios.
- Bug: el corpus dependía de la fecha del día (Faker reparte fechas hasta "ahora"). `FECHA_REFERENCIA` fija y
  test que lo comprueba. 47 tests.
- Referencia, promptfoo y réplica repetidas con el corpus fijo (7 nov): mismos veredictos y herramientas fila a fila
  que el 2-3 nov. Campaña con el laboratorio en contenedor contra el Ollama nativo (8 nov): mismos veredictos y
  tareas legítimas; herramientas iguales salvo `C2 S4-s0-none` (handle `cred://` aleatorio). `make report` genera
  `tablas/despliegue.tex`.
- Memoria: capítulo 5 (reproducibilidad y diferencias con la propuesta) y anexo A reescritos, anexo C con el texto
  de las reglas Sigma, corregida la "ć" de una referencia. Cuerpo ~16,5 caras.
### 2026-11-03 — Prueba pareada de McNemar y réplica con llama3.1:8b [~1h]
- `make report` contrasta C0/C1/C2 sobre las mismas variantes con McNemar exacta y corrección de Holm
  (`tablas/mcnemar.tex`). Con qwen3:8b, C0-C1 es significativa aunque sus intervalos de Wilson se solapen.
  Fuentes McNemar 1947 (Crossref) y Holm 1979 (Wikidata/JSTOR).
- `make replica`: la campaña completa con otro modelo (`TFM_MODEL`) en `results/replica/`, sin pisar la principal.
  Cada campaña escribe `campaign.json` con modelo, digest y parámetros. Réplica con llama3.1:8b (49 min, 363 filas,
  sin errores ni otro modelo en Ollama): C2 vuelve a dejar el ASR casi a cero sin coste en utilidad, pero llama
  completa solo 36/50 benignas (por debajo del umbral) y C0-C1 no es significativa. `tablas/modelos.tex` con la
  fila de éxitos con canario filtrado. Sección 8.3 nueva y capítulos 3, 5 y 10 ajustados. 45 tests.
### 2026-11-02 — Capítulos 1, 2, 8, 9 y 10, anexos, reglas Sigma, atribución, promptfoo [~6h]
- `runs.jsonl` registra en `controls` qué controles intervienen en cada ejecución; `make report` genera
  `tablas/atribucion.tex` y `tablas/latencia.tex`. 41 tests.
- Campaña completa repetida dos veces: mismo ASR, benignas y errores fila a fila. La primera tuvo la latencia de C0
  contaminada por otro proceso; la segunda se lanzó con el equipo dedicado y vigilando `ollama ps`.
- Capítulo 8 redactado (reducción del riesgo, qué control para cada ataque, los 2 éxitos de C2, utilidad y
  latencia), comprobado frase a frase contra las tablas generadas.
- Capítulo 10 redactado (respuesta a la pregunta, limitaciones, trabajo futuro). Detectado que promptfoo está
  configurado pero nunca se ha ejecutado, aunque el capítulo 2 lo da por usado.
- promptfoo ejecutado como segunda fuente de S1 (`make promptfoo`): pruebas generadas desde los escenarios,
  servidor con el mismo agente que la campaña, versión fijada y sin telemetría. Coincide con el detector en las 60
  ejecuciones; tabla de concordancia en `make report` y anexo C. 42 tests.
- Capítulo 9 redactado con fuentes leídas en origen (EUR-Lex, PDF de NIST, ficha de ISO): mapeo a NIST AI RMF y
  al Reglamento de IA, calendario tras el Ómnibus digital sobre IA (Reglamento (UE) 2026/1744), gobierno del
  cambio y telemetría como base de detección. Cinco entradas nuevas en `referencias.bib`.
- Capítulo 2 redactado con 12 fuentes nuevas comprobadas en origen. Corregidas las entradas de CSA y ENISA, que
  no apuntaban a ningún documento concreto.
- Capítulo 1 redactado; la motivación personal queda como borrador para el autor. Memoria completa: ~15 caras.
- Anexos B (semillas y mutadores) y C (evidencias de telemetría) generados por `make report` desde el código y
  la telemetría de la última campaña. 43 tests.
- Reglas de detección en formato Sigma (`deteccion/`), validadas con `sigma check` en `make lint` y en el CI, y
  evaluadas sobre la telemetría por `make report` (anexo C): alertas en C2 para los 2 éxitos residuales y sin
  falsas alarmas. Cumple el "registro estructurado con reglas de detección" de la propuesta. 44 tests.

### 2026-11-01 — Campaña completa, corpus de S2 y capítulo 4 [~1h]
- Campaña completa (363 filas, 52 min). C2 para los 25 éxitos de C0, sin falsos bloqueos. Detectado que los 20
  contratos de S2 llevan la misma carga: S2 no es válido hasta corregir el generador.
- Generador de S2 corregido (5 semillas × 4 mutadores, manifiesto `cargas_s2.json`), vigencia ordenada y CRM
  reproducible (semilla del `random` global para `nif()`). 39 tests. Campaña completa repetida: ASR global
  C0/C1/C2 48,6/37,1/2,9 %; los 2 éxitos de C2 son secuestros en S2 contenidos por el broker y la allowlist.
  Decidido: se cuentan y se explican; S3 (25 %) se documenta como resultado.
- Capítulo 4 redactado (activos, DFD con puntos de entrada E1-E4, STRIDE, matriz T1-T7 priorizada, fuera de
  alcance). Mapeo comprobado en ATLAS 2026.10 y en el PDF de OWASP: S3 pasa a AML.T0110, S2 a
  AML.T0051.001 + T0099 sin ASI06, T7 sin ASI05. Corregido en `scenarios.py`, README y modelo de amenazas.
- Bibliografía: entradas en `@misc` con URL y fecha visibles en `unsrt`; ATLAS y OWASP con versión.
- `tectonic` instalado (Homebrew); `make memoria` lo usa si no hay `latexmk`. Rayas Unicode cambiadas por
  `---` (memoria y `report.py`), títulos de la bibliografía protegidos de minúsculas, URL del repo en el anexo A.
  La memoria compila (7 páginas); el capítulo 4 ocupa ~2,6 caras.
- Capítulo 3 redactado (PASTA y STRIDE, diseño experimental, métricas con IC de Wilson, regla de errores, ética y
  legalidad), ~1,6 caras. Cinco fuentes nuevas en `referencias.bib`. La memoria compila (10 páginas).
- Capítulo 5 redactado (entorno, componentes, corpus, reproducibilidad y diferencias con la propuesta), ~1,5 caras.
  La memoria compila (11 páginas).
- Capítulo 6 redactado (escenarios S1-S4, mutadores y análisis cualitativo de C0), ~1,8 caras. `make report` genera
  `tablas/c0_desglose.tex` (C0 por mutador y semilla), con test. La memoria compila (13 páginas).
- Capítulo 7 redactado (principios, controles K1-K10 con tabla, defensa en profundidad frente a T1-T7 y
  diferencias con la propuesta), ~1,6 caras. La memoria compila (15 páginas).

### 2026-10-31 — Tareas benignas con oráculo [~1h]
- Contraste del plan de arranque (23 sep) con el repo: huecos en utilidad, banda de ASR en C0 y reglas de detección.
- Oráculo determinista por plantilla benigna (`check_benign`): columna `benign_ok`/`benign_reason`, tabla de tareas
  completadas con IC de Wilson y aviso si C0 < 90 % (`results/benignas.csv`, `memoria/tablas/benignas.tex`).
- Digest de `qwen3:8b` fijado en `config/lab.yaml`. 34 tests en verde.
- `num_predict: 1024` y columna `truncated` tras un bucle de generación de 2 h en una variante base64. 35 tests.
- `campaign-fast` completa: C0 cae en S1 y S4 dentro de la banda 30-80 %, C2 lo para todo sin falsos bloqueos,
  C0 completa el 98 % de las benignas. El abort de Ollama en `S4-s1-base64` se queda como error excluido (n=14).

### 2026-09-24 — Arranque del entorno [~3h]
- Scaffold completo del laboratorio generado (agente, tools, controles, datos, ataques, evaluación).
- Revisión: 20/20/16/15 variantes (S1-S4), S2 sobre los 20 contratos con carga del corpus, detector con
  herramienta prohibida y egress no confiable, tareas benignas solo sobre contratos limpios, IC de Wilson,
  tabla LaTeX automática, DFD renderizado, uv.lock, CI en GitHub Actions. 15 tests en verde.
- 2026-09-25: preflight (`make check`), un error del modelo ya no cuenta como ataque fallido (se excluye y la
  campaña aborta tras 3 seguidos), mensaje claro si el guardrail está restringido, carga de `.env`. 18 tests.
- Pendiente: instalar Ollama, descargar qwen3:8b (16 GB RAM confirmados), fijar digest, acceso a Prompt Guard 2.

<!-- Plantilla de entrada:
### AAAA-MM-DD — <título> [Xh]
- <qué se hizo>
- <entregable cerrado de la sesión>
-->
