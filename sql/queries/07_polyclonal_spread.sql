-- For each carbapenemase: how many distinct clones carry it, and over what period
SELECT h.element_symbol,
       count(DISTINCT t.st)        AS clones,
       count(DISTINCT h.sample_id) AS isolates,
       min(s.year) AS first_year,
       max(s.year) AS last_year
FROM amrfinder_hits h
JOIN current_run c ON c.run_id = h.run_id
JOIN typing  t ON t.sample_id = h.sample_id AND t.run_id = c.run_id
JOIN samples s ON s.sample_id = h.sample_id
WHERE h.drug_subclass ILIKE '%CARBAPENEM%'
  AND h.element_symbol LIKE 'bla%'
GROUP BY h.element_symbol
ORDER BY isolates DESC;
