-- ¿Que proporcion de la coleccion tiene un candidato reportado?
WITH refs AS (SELECT DISTINCT k_locus FROM phage_refs)
SELECT CASE
           WHEN t.k_type = 'Capsule null'  THEN 'Capsula ausente'
           WHEN r.k_locus IS NOT NULL      THEN 'Con candidato'
           ELSE 'Sin candidato reportado'
       END AS estado,
       count(*) AS aislados,
       string_agg(DISTINCT t.k_locus, ', ' ORDER BY t.k_locus) AS tipos_capsulares
FROM typing t
JOIN corrida_actual c ON c.run_id = t.run_id
LEFT JOIN refs r ON r.k_locus = t.k_locus
GROUP BY 1
ORDER BY aislados DESC;
