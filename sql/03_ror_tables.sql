-- Contingency tables for ROR
-- a = PS cases with drug+event; background = all deduped cases
SELECT ci.ingredient, r.pt, count(DISTINCT ci.primaryid) AS a
FROM case_ing ci JOIN reac r ON r.primaryid = ci.primaryid
GROUP BY ci.ingredient, r.pt;           -- per drug-event a values

SELECT r.pt, count(DISTINCT r.primaryid) AS n
FROM reac r JOIN cases c ON r.primaryid = c.primaryid
GROUP BY r.pt;                          -- background event totals
