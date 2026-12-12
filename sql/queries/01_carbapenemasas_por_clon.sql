-- ¿Qué carbapenemasas carga cada clon?
SELECT t.species,
       t.st,
       count(DISTINCT t.sample_id) AS aislados,
       string_agg(DISTINCT h.element_symbol, ', ') AS carbapenemasas
FROM typing t
JOIN corrida_actual c ON c.run_id = t.run_id
LEFT JOIN amrfinder_hits h
       ON h.sample_id = t.sample_id
      AND h.run_id    = t.run_id
      AND h.element_type  = 'AMR'
      AND h.drug_subclass ILIKE '%CARBAPENEM%'
GROUP BY t.species, t.st
ORDER BY aislados DESC, t.st;
