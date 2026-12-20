-- StudentSphere PG Finder upgrade for TiDB.
-- Select the studentsphere database in TiDB Cloud before running this file.
-- Run each ALTER statement separately.
-- IMPORTANT: Check INFORMATION_SCHEMA first. Skip any column that already exists.
-- Existing rows are preserved; new values will be NULL until supplied by an owner.

-- Run ONLY if stays.property_rules does not already exist:
ALTER TABLE stays ADD COLUMN property_rules VARCHAR(1000) NULL;

-- Run ONLY if stays.faq does not already exist:
ALTER TABLE stays ADD COLUMN faq TEXT NULL;
