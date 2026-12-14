-- How does the carbapenemase landscape change year by year?
SELECT s.year,
       count(DISTINCT s.sample_id) AS isolates,
       count(DISTINCT h.sample_id) FILTER (WHERE h.element_symbol LIKE 'blaNDM%') AS with_ndm,
       count(DISTINCT h.sample_id) FILTER (WHERE h.element_symbol LIKE 'blaKPC%') AS with_kpc,
       count(DISTINCT h.sample_id) FILTER (WHERE h.element_symbol LIKE 'blaIMP%') AS with_imp
FROM samples s
JOIN current_run c ON TRUE
LEFT JOIN amrfinder_hits h
       ON h.sample_id = s.sample_id AND h.run_id = c.run_id
GROUP BY s.year
ORDER BY s.year;
