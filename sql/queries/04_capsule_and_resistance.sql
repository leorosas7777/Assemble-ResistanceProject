-- Bridge to the phage analysis: capsule type versus resistance burden
SELECT t.k_locus,
       t.species,
       count(DISTINCT t.sample_id) AS isolates,
       string_agg(DISTINCT t.st, ', ') AS clones,
       round(avg(x.amr_genes), 1)      AS mean_amr_genes,
       bool_or(x.has_carbapenemase)    AS carbapenemase
FROM typing t
JOIN current_run c ON c.run_id = t.run_id
JOIN LATERAL (
    SELECT count(*) FILTER (WHERE h.element_type = 'AMR') AS amr_genes,
           bool_or(h.drug_subclass ILIKE '%CARBAPENEM%')  AS has_carbapenemase
    FROM amrfinder_hits h
    WHERE h.sample_id = t.sample_id AND h.run_id = t.run_id
) x ON TRUE
GROUP BY t.k_locus, t.species
ORDER BY isolates DESC;
