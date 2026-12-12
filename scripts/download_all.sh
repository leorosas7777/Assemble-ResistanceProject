#!/usr/bin/env bash
set -u
OUT=data/raw
mkdir -p "$OUT"

for ronda in 1 2 3 4; do
  faltan=()
  while read -r acc; do
    ok=1
    for r in 1 2; do
      f="$OUT/${acc}_${r}.fastq.gz"
      if [ ! -s "$f" ] || ! gzip -t "$f" 2>/dev/null; then ok=0; fi
    done
    if [ "$ok" -ne 1 ]; then
      rm -f "$OUT/${acc}"_*.fastq.gz
      faltan+=("$acc")
    fi
  done < <(tail -n +2 config/samples.tsv | cut -f1)

  echo "=== Ronda $ronda: faltan ${#faltan[@]} muestras ==="
  [ "${#faltan[@]}" -eq 0 ] && break
  printf '%s\n' "${faltan[@]}" | xargs -P 3 -I{} fastq-dl --accession {} --outdir "$OUT"
done

echo "Terminado. Archivos: $(ls "$OUT"/*.fastq.gz 2>/dev/null | wc -l)"
