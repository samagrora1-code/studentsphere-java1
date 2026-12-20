-- Run each statement on its own in the TiDB SQL Editor (existing data is kept).
-- Needed by the new details page, room photos and owner notes/rules:
ALTER TABLE test.photos ADD COLUMN room_id INT NULL;
ALTER TABLE test.stays ADD COLUMN nearby_notes VARCHAR(500) NULL;
ALTER TABLE test.stays ADD COLUMN rules VARCHAR(1000) NULL;
-- Earlier migrations (nearby_college, description, facilities, stay_rooms, owner_name, address, owner_email, is_admin)
-- must already be applied. Skip any statement that says "Duplicate column".
