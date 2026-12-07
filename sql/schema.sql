CREATE TABLE IF NOT EXISTS samples (
    sample_id        TEXT PRIMARY KEY,
    accession        TEXT,
    species_declared TEXT,
    collection_date  DATE,
    location         TEXT
);
