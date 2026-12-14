CREATE TABLE IF NOT EXISTS samples (
    sample_id   TEXT PRIMARY KEY,
    biosample   TEXT,
    year        INT,
    country     TEXT,
    city        TEXT,
    read_count  BIGINT
);

CREATE TABLE IF NOT EXISTS pipeline_runs (
    run_id            SERIAL PRIMARY KEY,
    label             TEXT UNIQUE NOT NULL,
    git_commit        TEXT,
    snakemake_version TEXT,
    started_at        TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS assemblies (
    sample_id    TEXT REFERENCES samples(sample_id),
    run_id       INT  REFERENCES pipeline_runs(run_id),
    n_contigs    INT,
    total_length BIGINT,
    n50          INT,
    gc_percent   NUMERIC(4,2),
    PRIMARY KEY (sample_id, run_id)
);

CREATE TABLE IF NOT EXISTS typing (
    sample_id        TEXT REFERENCES samples(sample_id),
    run_id           INT  REFERENCES pipeline_runs(run_id),
    species          TEXT,
    st               TEXT,
    k_locus          TEXT,
    k_type           TEXT,
    o_locus          TEXT,
    virulence_score  INT,
    resistance_score INT,
    PRIMARY KEY (sample_id, run_id)
);

CREATE TABLE IF NOT EXISTS amrfinder_hits (
    hit_id        BIGSERIAL PRIMARY KEY,
    sample_id     TEXT REFERENCES samples(sample_id),
    run_id        INT  REFERENCES pipeline_runs(run_id),
    element_symbol TEXT,
    element_name   TEXT,
    element_type   TEXT,
    element_subtype TEXT,
    drug_class     TEXT,
    drug_subclass  TEXT,
    contig_id      TEXT,
    start_pos      BIGINT,
    stop_pos       BIGINT,
    pct_identity   NUMERIC(5,2),
    pct_coverage   NUMERIC(5,2),
    tool_version   TEXT,
    db_version     TEXT
);

CREATE INDEX IF NOT EXISTS idx_hits_sample ON amrfinder_hits(sample_id);
CREATE INDEX IF NOT EXISTS idx_hits_symbol ON amrfinder_hits(element_symbol);
CREATE INDEX IF NOT EXISTS idx_hits_type   ON amrfinder_hits(element_type);

CREATE OR REPLACE VIEW virulence_hits AS
    SELECT * FROM amrfinder_hits WHERE element_type = 'VIRULENCE';

CREATE TABLE IF NOT EXISTS phage_refs (
    ref_id       SERIAL PRIMARY KEY,
    k_locus      TEXT NOT NULL,
    k_type       TEXT,
    agente       TEXT NOT NULL,
    tipo_agente  TEXT,
    evidencia    TEXT,
    referencia   TEXT,
    UNIQUE (k_locus, agente)
);

CREATE INDEX IF NOT EXISTS idx_phage_refs_kl ON phage_refs(k_locus);
