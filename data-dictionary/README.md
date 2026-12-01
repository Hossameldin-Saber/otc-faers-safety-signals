# Data dictionary

Source: FDA FAERS (now AEMS) Quarterly Data Extracts, ASCII format,
2021q4-2026q3 (20 quarters): https://fis.fda.gov/extensions/FPD-QDE-FAERS/FPD-QDE-FAERS.html

Quarterly tables used ($-delimited ASCII):
- DEMO: one row per case version (primaryid, caseid, caseversion, fda_dt, reporter_country, ...)
- DRUG: one row per drug per case (primaryid, drug_seq, role_cod [PS/SS/C/I], drugname, prod_ai, ...)
- REAC: one row per adverse event term per case (primaryid, pt [MedDRA Preferred Term])
- DELETE (Deleted/): caseids FDA asks users to remove

Derived tables (built by sql/ scripts):
- cases: deduplicated cases (latest version per caseid, DELETE-listed removed). N = 7,160,592
- case_ing: case -> ingredient mapping (primary-suspect only). 199,558 pairs
- ing_pt: per ingredient-event PS case counts (a values)
- pt_totals: background event counts across all deduped cases
- opioid_cases: cases with an opioid as primary suspect (sensitivity exclusion)

ROR = (a/b)/(c/d), 95% CI by log method, pairs with a >= 3 kept.
Signal threshold: lower 95% CI bound > 1.
