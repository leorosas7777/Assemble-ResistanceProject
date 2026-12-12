-- ¿Cómo cambian las carbapenemasas por año?
SELECT s.year,
       count(DISTINCT s.sample_id) AS aislados,
       count(DISTINCT h.sample_id) FILTER (WHERE h.element_symbol LIKE 'blaNDM%') AS con_ndm,
       count(DISTINCT h.sample_id) FILTER (WHERE h.element_symbol LIKE 'blaKPC%') AS con_kpc,
       count(DISTINCT h.sample_id) FILTER (WHERE h.element_symbol LIKE 'blaIMP%') AS con_imp
FROM samples s
JOIN corrida_actual c ON TRUE
LEFT JOIN amrfinder_hits h ON h.sample_id = s.sample_id AND h.run_id = c.run_id
GROUP BY s.year
ORDER BY s.year;
