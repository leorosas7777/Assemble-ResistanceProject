-- Composicion clonal de cada anio
SELECT s.year, t.st, count(*) AS aislados
FROM samples s
JOIN corrida_actual c ON TRUE
JOIN typing t ON t.sample_id = s.sample_id AND t.run_id = c.run_id
GROUP BY s.year, t.st
HAVING count(*) >= 2
ORDER BY s.year, aislados DESC;
