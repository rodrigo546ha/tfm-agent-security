# Memoria (LaTeX)

Plantilla de la memoria del TFM. **Respeta el límite de 20 caras** del máster, contando el cuerpo, la
bibliografía y los anexos (págs. 4-23 del PDF); solo quedan fuera la portada, el resumen y el índice. Para que
quepa: márgenes de 2 cm, bibliografía a dos columnas en letra pequeña y anexos en letra pequeña con tablas que se
parten entre páginas. Cada sección lleva en comentario el número de caras orientativo y qué contar (calculado con
los márgenes anteriores, de 2,4 cm). Tras cualquier cambio, comprueba que el PDF no pasa de la pág. 23.

## Compilar
`make memoria` usa `latexmk` si está instalado y, si no, `tectonic` (`brew install tectonic`, ~20 MB; descarga
los paquetes que necesita la primera vez). Con tectonic (XeTeX) escribe las rayas como `--`/`---`, no como
caracteres Unicode, o no saldrán con la fuente T1.
```bash
latexmk -pdf memoria.tex        # encadena pdflatex + bibtex + pdflatex + pdflatex
tectonic memoria.tex            # alternativa ligera: resuelve bibtex y las pasadas solo
# o manualmente:
pdflatex memoria ; bibtex memoria ; pdflatex memoria ; pdflatex memoria
```

## Figuras
Exporta a `figuras/` y descomenta los `\includegraphics`:
- `figuras/dfd.png`  <- `../docs/threat-model/dfd.mmd` (Mermaid; usa mermaid.live o `mmdc`)
- `figuras/asr.png`  <- `../results/asr.png` (lo genera `make report`)

## Tablas de resultados
Rellena la tabla \ref{tab:asr} con `../results/asr.csv`.

## Bibliografía
BibTeX clásico (`referencias.bib`, estilo `unsrt`). Para cambiar a biblatex+biber, ver el bloque comentado
en el preámbulo de `memoria.tex`.
