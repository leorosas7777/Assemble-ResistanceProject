-- Cada carbapenemasa: en cuantos clones distintos aparece y en que ventana temporal
SELECT h.element_symbol,
       count(DISTINCT t.st)        AS clones,
       count(DISTINCT h.sample_id) AS aislados,
       min(s.year) AS primer_anio,
       max(s.year) AS ultimo_anio
FROM amrfinder_hits h
JOIN corrida_actual c ON c.run_id = h.run_id
JOIN typing  t ON t.sample_id = h.sample_id AND t.run_id = c.run_id
JOIN samples s ON s.sample_id = h.sample_id
WHERE h.drug_subclass ILIKE '%CARBAPENEM%'
  AND h.element_symbol LIKE 'bla%'
GROUP BY h.element_symbol
ORDER BY aislados DESC;
