-- One-line summary per isolate
SELECT s.sample_id, s.year, t.species, t.st, t.k_locus, t.o_locus,
       a.n_contigs, a.total_length, a.n50,
       t.virulence_score AS vir, t.resistance_score AS res,
       count(h.hit_id) FILTER (WHERE h.element_type = 'AMR') AS amr_genes
FROM samples s
JOIN current_run c ON TRUE
JOIN typing     t ON t.sample_id = s.sample_id AND t.run_id = c.run_id
JOIN assemblies a ON a.sample_id = s.sample_id AND a.run_id = c.run_id
LEFT JOIN amrfinder_hits h
       ON h.sample_id = s.sample_id AND h.run_id = c.run_id
GROUP BY s.sample_id, s.year, t.species, t.st, t.k_locus, t.o_locus,
         a.n_contigs, a.total_length, a.n50, t.virulence_score, t.resistance_score
ORDER BY t.species, t.st, s.sample_id;
