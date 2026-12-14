-- Clonal composition of each year: was the 2017 peak a single-clone outbreak?
SELECT s.year, t.st, count(*) AS isolates
FROM samples s
JOIN current_run c ON TRUE
JOIN typing t ON t.sample_id = s.sample_id AND t.run_id = c.run_id
GROUP BY s.year, t.st
HAVING count(*) >= 2
ORDER BY s.year, isolates DESC;
