-- Run each statement on its own in the TiDB SQL Editor. Existing data is not touched.
-- PATH A: you have NOT created test.stay_rooms yet. Run all of these:
ALTER TABLE test.stays ADD COLUMN nearby_college VARCHAR(120) NULL;
ALTER TABLE test.stays ADD COLUMN description VARCHAR(1000) NULL;
ALTER TABLE test.stays ADD COLUMN facilities VARCHAR(200) NULL;
CREATE TABLE test.stay_rooms (id INT AUTO_INCREMENT PRIMARY KEY, stay_id INT NOT NULL, sharing INT NOT NULL, rent DECIMAL(10,2) NOT NULL, rooms_available INT NOT NULL DEFAULT 0, room_description VARCHAR(500) NULL, deposit DECIMAL(10,2) NULL, deposit_refundable VARCHAR(20) NULL, deposit_conditions VARCHAR(300) NULL, UNIQUE KEY uq_stay_sharing (stay_id, sharing));

-- PATH B: you ALREADY created test.stay_rooms in the previous step. Run only these two:
-- ALTER TABLE test.stay_rooms CHANGE COLUMN beds_available rooms_available INT NOT NULL DEFAULT 0;
-- ALTER TABLE test.stay_rooms ADD COLUMN room_description VARCHAR(500) NULL;
-- (If the CHANGE statement fails, run instead:
--  ALTER TABLE test.stay_rooms ADD COLUMN rooms_available INT NOT NULL DEFAULT 0;
--  UPDATE test.stay_rooms SET rooms_available = beds_available;)
