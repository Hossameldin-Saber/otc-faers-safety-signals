-- Map primary-suspect drug rows to the 10 OTC ingredients
-- prod_ai is FDA-standardized active ingredient; combinations are "\"-separated
-- A case counts for every ingredient in a combination product
-- Salt forms fold to the base ingredient (prefix match): e.g. NAPROXEN SODIUM -> NAPROXEN
-- Isomers kept separate: esomeprazole, levocetirizine, desloratadine NOT folded in
SELECT d.primaryid, <ingredient> AS ingredient
FROM drug d JOIN cases c ON d.primaryid = c.primaryid
WHERE d.role_cod = 'PS';
