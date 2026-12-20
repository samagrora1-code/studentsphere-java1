-- Run each statement on its own in the TiDB SQL Editor (existing data is kept).
-- Needs migration_stage5.sql (room_id, nearby_notes, rules) to be applied first.
ALTER TABLE test.stays ADD COLUMN maps_link VARCHAR(500) NULL;
ALTER TABLE test.items ADD COLUMN description VARCHAR(1000) NULL;
