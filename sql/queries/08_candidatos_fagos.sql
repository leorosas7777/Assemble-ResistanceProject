-- Para cada aislado: su tipo capsular, su carga de resistencia,
-- y los fagos o depolimerasas reportados contra esa capsula.
-- Los candidatos provienen de literatura y REQUIEREN confirmacion experimental.
WITH refs AS (
    SELECT k_locus, string_agg(DISTINCT agente, '; ') AS agentes
    FROM phage_refs
    GROUP BY k_locus
),
amr AS (
    SELECT sample_id, run_id, count(*) AS genes_amr
    FROM amrfinder_hits
    WHERE element_type = 'AMR'
    GROUP BY sample_id, run_id
)
SELECT t.sample_id,
       t.st,
       t.k_locus,
       t.resistance_score AS res,
       a.genes_amr,
       CASE
           WHEN t.k_type = 'Capsule null' THEN '(sin capsula: no aplica)'
           WHEN r.agentes IS NULL         THEN '(sin candidato reportado)'
           ELSE r.agentes
       END AS candidatos
FROM typing t
JOIN corrida_actual c ON c.run_id = t.run_id
LEFT JOIN amr  a ON a.sample_id = t.sample_id AND a.run_id = t.run_id
LEFT JOIN refs r ON r.k_locus   = t.k_locus
ORDER BY (t.k_type = 'Capsule null'),
         (r.agentes IS NULL),
         a.genes_amr DESC NULLS LAST;
