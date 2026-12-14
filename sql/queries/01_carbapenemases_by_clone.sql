-- Which carbapenemase does each clone carry?
SELECT t.species,
       t.st,
       count(DISTINCT t.sample_id) AS isolates,
       string_agg(DISTINCT h.element_symbol, ', ') AS carbapenemases
FROM typing t
JOIN current_run c ON c.run_id = t.run_id
LEFT JOIN amrfinder_hits h
       ON h.sample_id = t.sample_id
      AND h.run_id    = t.run_id
      AND h.element_type  = 'AMR'
      AND h.drug_subclass ILIKE '%CARBAPENEM%'
GROUP BY t.species, t.st
ORDER BY isolates DESC, t.st;
