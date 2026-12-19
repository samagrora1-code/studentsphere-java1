package com.studentsphere;

import java.util.*;

/** Room-sharing options (1, 2 or 3 sharing) for each stay. */
final class Rooms {
    private Rooms() {}

    /** Adds a "rooms" list (possibly empty) to every stay map. */
    static void attach(List<Map<String, Object>> stays) {
        if (stays.isEmpty()) return;
        StringBuilder in = new StringBuilder();
        Object[] ids = new Object[stays.size()];
        Map<Long, Map<String, Object>> byId = new HashMap<>();
        for (int i = 0; i < stays.size(); i++) {
            in.append(i == 0 ? "?" : ",?");
            ids[i] = stays.get(i).get("id");
            stays.get(i).put("rooms", new ArrayList<Map<String, Object>>());
            byId.put(((Number) ids[i]).longValue(), stays.get(i));
        }
        List<Map<String, Object>> rows = Db.query(
            "SELECT stay_id, sharing, rent, rooms_available, room_description, deposit, deposit_refundable, deposit_conditions "
            + "FROM stay_rooms WHERE stay_id IN (" + in + ") ORDER BY sharing", ids);
        for (Map<String, Object> r : rows) {
            Map<String, Object> stay = byId.get(((Number) r.get("stay_id")).longValue());
            if (stay != null) {
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> list = (List<Map<String, Object>>) stay.get("rooms");
                list.add(r);
            }
        }
    }

    static void save(long stayId, List<Map<String, Object>> rooms) {
        for (Map<String, Object> r : rooms) {
            Db.update("INSERT INTO stay_rooms (stay_id, sharing, rent, rooms_available, room_description, deposit, deposit_refundable, deposit_conditions) VALUES (?,?,?,?,?,?,?,?)",
                      stayId, r.get("sharing"), r.get("rent"), r.get("rooms"), r.get("description"),
                      r.get("deposit"), r.get("refundable"), r.get("conditions"));
        }
    }
}
