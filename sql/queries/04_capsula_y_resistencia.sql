-- Puente hacia la fase de fagos: tipo capsular contra carga de resistencia
SELECT t.k_locus,
       t.species,
       count(DISTINCT t.sample_id) AS aislados,
       string_agg(DISTINCT t.st, ', ') AS clones,
       round(avg(x.genes_amr), 1)  AS prom_genes_amr,
       bool_or(x.tiene_carbapenemasa) AS carbapenemasa
FROM typing t
JOIN corrida_actual c ON c.run_id = t.run_id
JOIN LATERAL (
    SELECT count(*) FILTER (WHERE h.element_type = 'AMR') AS genes_amr,
           bool_or(h.drug_subclass ILIKE '%CARBAPENEM%')  AS tiene_carbapenemasa
    FROM amrfinder_hits h
    WHERE h.sample_id = t.sample_id AND h.run_id = t.run_id
) x ON TRUE
GROUP BY t.k_locus, t.species
ORDER BY aislados DESC;
