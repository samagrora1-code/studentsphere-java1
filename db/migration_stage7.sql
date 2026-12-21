-- Stage 7: optional location for resources (items).
-- Run each statement on its own (existing data is kept). Skip any that say "Duplicate column".
-- On TiDB Cloud with the default database, prefix the table with test. (for example test.items).
ALTER TABLE items ADD COLUMN area VARCHAR(80) NULL;
ALTER TABLE items ADD COLUMN lat DOUBLE NULL;
ALTER TABLE items ADD COLUMN lng DOUBLE NULL;
