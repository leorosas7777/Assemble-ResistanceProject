-- Aislados que combinan virulencia alta con carbapenemasa: los de mayor preocupacion clinica
SELECT t.sample_id,
       t.species,
       t.st,
       t.k_locus,
       t.virulence_score  AS vir,
       t.resistance_score AS res,
       count(h.hit_id) FILTER (WHERE h.element_type = 'AMR') AS genes_amr,
       string_agg(DISTINCT h.element_symbol, ', ')
         FILTER (WHERE h.drug_subclass ILIKE '%CARBAPENEM%') AS carbapenemasas
FROM typing t
JOIN corrida_actual c ON c.run_id = t.run_id
LEFT JOIN amrfinder_hits h
       ON h.sample_id = t.sample_id AND h.run_id = t.run_id
GROUP BY t.sample_id, t.species, t.st, t.k_locus,
         t.virulence_score, t.resistance_score
HAVING t.virulence_score >= 1 AND t.resistance_score >= 2
ORDER BY t.virulence_score DESC, genes_amr DESC;
