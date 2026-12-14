-- What fraction of the collection has a reported candidate?
WITH refs AS (SELECT DISTINCT k_locus FROM phage_refs)
SELECT CASE
           WHEN t.k_type = 'Capsule null' THEN 'Capsule null'
           WHEN r.k_locus IS NOT NULL     THEN 'Candidate reported'
           ELSE 'No candidate reported'
       END AS status,
       count(*) AS isolates,
       string_agg(DISTINCT t.k_locus, ', ' ORDER BY t.k_locus) AS capsule_types
FROM typing t
JOIN current_run c ON c.run_id = t.run_id
LEFT JOIN refs r ON r.k_locus = t.k_locus
GROUP BY 1
ORDER BY isolates DESC;
