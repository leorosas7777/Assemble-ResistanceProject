#!/usr/bin/env bash
set -u
OUT=data/raw
mkdir -p "$OUT"

for ronda in 1 2 3 4; do
  missing=()
  while read -r acc; do
    ok=1
    for r in 1 2; do
      f="$OUT/${acc}_${r}.fastq.gz"
      if [ ! -s "$f" ] || ! gzip -t "$f" 2>/dev/null; then ok=0; fi
    done
    if [ "$ok" -ne 1 ]; then
      rm -f "$OUT/${acc}"_*.fastq.gz
      missing+=("$acc")
    fi
  done < <(tail -n +2 config/samples.tsv | cut -f1)

  echo "=== Round $ronda: missing ${#missing[@]} muestras ==="
  [ "${#missing[@]}" -eq 0 ] && break
  printf '%s\n' "${missing[@]}" | xargs -P 3 -I{} fastq-dl --accession {} --outdir "$OUT"
done

echo "Done. Files: $(ls "$OUT"/*.fastq.gz 2>/dev/null | wc -l)"
