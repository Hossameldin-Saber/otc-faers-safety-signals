-- FAERS deduplication per FDA guidance
-- 1. Remove cases listed in the quarterly DELETE files
-- 2. For remaining duplicate case IDs, keep the latest version (max primaryid per caseid)
CREATE TABLE cases AS
SELECT d.primaryid, d.caseid, d.caseversion, d.fda_dt, d.reporter_country, d.quarter
FROM demo d
JOIN (SELECT caseid, MAX(primaryid) AS mp FROM demo GROUP BY caseid) m
  ON d.caseid = m.caseid AND d.primaryid = m.mp
WHERE d.caseid NOT IN (SELECT caseid FROM deleted);
