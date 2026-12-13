#!/usr/bin/env python3
"""Carga los resultados del pipeline a PostgreSQL de forma idempotente."""
import argparse, csv, glob, os, subprocess
from pathlib import Path

import psycopg


def load_env(path=".env"):
    env = {}
    if Path(path).exists():
        for line in Path(path).read_text().splitlines():
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                k, v = line.split("=", 1)
                env[k] = v
    return env


def connect():
    e = load_env()
    return psycopg.connect(
        host=os.environ.get("PGHOST", "localhost"),
        port=os.environ.get("PGPORT", "5432"),
        dbname=e.get("POSTGRES_DB", "amr_surveillance"),
        user=e.get("POSTGRES_USER", "amr"),
        password=e.get("POSTGRES_PASSWORD", ""),
    )


def sh(cmd, default=None):
    try:
        return subprocess.check_output(cmd, shell=True, text=True).strip()
    except Exception:
        return default


def pick(cols, *names):
    for n in names:
        if n in cols:
            return n
    for n in names:
        for c in cols:
            if n.lower() in c.lower():
                return c
    return None


def assembly_stats(path):
    lens, gc, cur = [], 0, []

    def flush():
        nonlocal gc
        if cur:
            seq = "".join(cur).upper()
            lens.append(len(seq))
            gc += seq.count("G") + seq.count("C")

    for line in open(path):
        if line.startswith(">"):
            flush()
            cur.clear()
        else:
            cur.append(line.strip())
    flush()
    total = sum(lens)
    lens.sort(reverse=True)
    acc = n50 = 0
    for L in lens:
        acc += L
        if acc >= total / 2:
            n50 = L
            break
    return dict(
        n_contigs=len(lens),
        total_length=total,
        n50=n50,
        gc_percent=round(gc / total * 100, 2) if total else None,
    )


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--samples", required=True)
    ap.add_argument("--amr", required=True)
    ap.add_argument("--kleborate", required=True)
    ap.add_argument("--genomes", required=True, help="carpeta con los .fna")
    ap.add_argument("--db-dir", required=True)
    ap.add_argument("--label", default=None)
    ap.add_argument("--snakemake-version", default=None)
    ap.add_argument("--touch", default=None)
    a = ap.parse_args()

    label = a.label or sh("git rev-parse --short HEAD", "sin-git")
    smk = a.snakemake_version or sh("snakemake --version", None)
    dbv = None
    latest = Path(a.db_dir) / "latest"
    if latest.exists():
        dbv = Path(os.path.realpath(latest)).name

    with connect() as conn, conn.cursor() as cur:
        # --- corrida ---
        cur.execute(
            """INSERT INTO pipeline_runs (label, git_commit, snakemake_version)
               VALUES (%s, %s, %s)
               ON CONFLICT (label) DO UPDATE SET snakemake_version = EXCLUDED.snakemake_version
               RETURNING run_id""",
            (label, label, smk),
        )
        run_id = cur.fetchone()[0]

        # --- muestras ---
        for r in csv.DictReader(open(a.samples), delimiter="\t"):
            cur.execute(
                """INSERT INTO samples (sample_id, biosample, year, country, city, read_count)
                   VALUES (%s,%s,%s,%s,%s,%s)
                   ON CONFLICT (sample_id) DO UPDATE SET
                     biosample=EXCLUDED.biosample, year=EXCLUDED.year,
                     country=EXCLUDED.country, city=EXCLUDED.city,
                     read_count=EXCLUDED.read_count""",
                (
                    r["sample_id"], r.get("biosample"),
                    int(r["year"]) if r.get("year", "").isdigit() else None,
                    r.get("country"), r.get("city"),
                    int(r["read_count"]) if r.get("read_count", "").isdigit() else None,
                ),
            )

        # --- ensamblajes ---
        for fna in sorted(glob.glob(f"{a.genomes}/*.fna")):
            s = Path(fna).stem
            st = assembly_stats(fna)
            cur.execute(
                """INSERT INTO assemblies (sample_id, run_id, n_contigs, total_length, n50, gc_percent)
                   VALUES (%s,%s,%s,%s,%s,%s)
                   ON CONFLICT (sample_id, run_id) DO UPDATE SET
                     n_contigs=EXCLUDED.n_contigs, total_length=EXCLUDED.total_length,
                     n50=EXCLUDED.n50, gc_percent=EXCLUDED.gc_percent""",
                (s, run_id, st["n_contigs"], st["total_length"], st["n50"], st["gc_percent"]),
            )

        # --- tipificacion ---
        rows = list(csv.DictReader(open(a.kleborate), delimiter="\t"))
        if rows:
            c = list(rows[0].keys())
            K = {k: pick(c, *v) for k, v in {
                "strain": ("strain", "Name"), "species": ("species",), "st": ("ST",),
                "k_locus": ("K_locus",), "k_type": ("K_type",), "o_locus": ("O_locus",),
                "vir": ("virulence_score",), "res": ("resistance_score",),
            }.items()}
            def gv(r, k):
                col = K[k]
                v = r.get(col) if col else None
                return None if v in ("", "-", None) else v
            for r in rows:
                vir, res = gv(r, "vir"), gv(r, "res")
                cur.execute(
                    """INSERT INTO typing (sample_id, run_id, species, st, k_locus, k_type,
                                           o_locus, virulence_score, resistance_score)
                       VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s)
                       ON CONFLICT (sample_id, run_id) DO UPDATE SET
                         species=EXCLUDED.species, st=EXCLUDED.st, k_locus=EXCLUDED.k_locus,
                         k_type=EXCLUDED.k_type, o_locus=EXCLUDED.o_locus,
                         virulence_score=EXCLUDED.virulence_score,
                         resistance_score=EXCLUDED.resistance_score""",
                    (gv(r, "strain"), run_id, gv(r, "species"), gv(r, "st"),
                     gv(r, "k_locus"), gv(r, "k_type"), gv(r, "o_locus"),
                     int(vir) if vir else None, int(res) if res else None),
                )

        # --- hallazgos de AMRFinderPlus ---
        cur.execute("DELETE FROM amrfinder_hits WHERE run_id = %s", (run_id,))
        rows = list(csv.DictReader(open(a.amr), delimiter="\t"))
        if rows:
            c = list(rows[0].keys())
            A = {k: pick(c, *v) for k, v in {
                "name": ("Name",), "sym": ("Element symbol", "Gene symbol"),
                "ename": ("Element name", "Sequence name"),
                "etype": ("Element type", "Type"), "esub": ("Element subtype", "Subtype"),
                "cls": ("Class",), "sub": ("Subclass",),
                "contig": ("Contig id", "Protein identifier"),
                "start": ("Start",), "stop": ("Stop",),
                "pid": ("% Identity to reference",), "pcov": ("% Coverage of reference",),
            }.items()}
            def ga(r, k):
                col = A[k]
                v = r.get(col) if col else None
                return None if v in ("", "NA", None) else v
            def num(v):
                try:
                    return float(v)
                except (TypeError, ValueError):
                    return None
            for r in rows:
                cur.execute(
                    """INSERT INTO amrfinder_hits (sample_id, run_id, element_symbol, element_name,
                         element_type, element_subtype, drug_class, drug_subclass, contig_id,
                         start_pos, stop_pos, pct_identity, pct_coverage, db_version)
                       VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)""",
                    (ga(r, "name"), run_id, ga(r, "sym"), ga(r, "ename"), ga(r, "etype"),
                     ga(r, "esub"), ga(r, "cls"), ga(r, "sub"), ga(r, "contig"),
                     num(ga(r, "start")), num(ga(r, "stop")),
                     num(ga(r, "pid")), num(ga(r, "pcov")), dbv),
                )
        conn.commit()

    if a.touch:
        Path(a.touch).parent.mkdir(parents=True, exist_ok=True)
        Path(a.touch).write_text(f"run_id={run_id}\nlabel={label}\ndb={dbv}\n")
    print(f"Cargado. run_id={run_id} label={label} db={dbv}")


if __name__ == "__main__":
    main()
