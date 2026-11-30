#!/usr/bin/env bash
# Ricompila in parallelo i manuali principali, ognuno in una cartella separata
# per evitare collisioni sui file indice condivisi (Abilita.idx, Incantesimi.idx, ...).
set -euo pipefail
cd "$(dirname "$0")"

BOOKS=(SADE SADE-Incantesimi-vol1 SADE-Incantesimi-vol2 SADE-MonstruousManual)
mkdir -p build

pids=()
for f in "${BOOKS[@]}"; do
  mkdir -p "build/$f"
  echo "Avvio build: $f"
  (
    latexmk -g -pdf -interaction=nonstopmode -halt-on-error \
      -outdir="build/$f" "$f.tex" > "build/$f/build.log" 2>&1 \
      && cp "build/$f/$f.pdf" "$f.pdf"
  ) &
  pids+=($!)
done

fail=0
for p in "${pids[@]}"; do
  if ! wait "$p"; then
    fail=1
  fi
done

if [ "$fail" -ne 0 ]; then
  echo "Almeno una build è fallita. Controlla build/*/build.log" >&2
  exit 1
fi
echo "Tutte le build sono completate. PDF aggiornati nella root."
