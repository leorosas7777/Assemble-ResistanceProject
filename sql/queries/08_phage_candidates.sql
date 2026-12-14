-- Per isolate: capsule type, resistance burden, and reported phages or
-- depolymerases against that capsule.
-- Candidates come from published literature and REQUIRE experimental confirmation.
WITH refs AS (
    SELECT k_locus, string_agg(DISTINCT agent, '; ') AS agents
    FROM phage_refs
    GROUP BY k_locus
),
amr AS (
    SELECT sample_id, run_id, count(*) AS amr_genes
    FROM amrfinder_hits
    WHERE element_type = 'AMR'
    GROUP BY sample_id, run_id
)
SELECT t.sample_id,
       t.st,
       t.k_locus,
       t.resistance_score AS res,
       a.amr_genes,
       CASE
           WHEN t.k_type = 'Capsule null' THEN '(capsule null: not applicable)'
           WHEN r.agents IS NULL          THEN '(no reported candidate)'
           ELSE r.agents
       END AS candidates
FROM typing t
JOIN current_run c ON c.run_id = t.run_id
LEFT JOIN amr  a ON a.sample_id = t.sample_id AND a.run_id = t.run_id
LEFT JOIN refs r ON r.k_locus   = t.k_locus
ORDER BY (t.k_type = 'Capsule null'),
         (r.agents IS NULL),
         a.amr_genes DESC NULLS LAST;
