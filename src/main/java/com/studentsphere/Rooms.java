package com.studentsphere;

import java.math.BigDecimal;
import java.util.*;

/** Room-sharing options (1, 2 or 3 sharing) for each stay. */
final class Rooms {
    private Rooms() {}

    /** Adds "rooms", "min_deposit" and "total_rooms" to every stay map. */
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
            "SELECT id, stay_id, sharing, rent, rooms_available, room_description, deposit, deposit_refundable, deposit_conditions "
            + "FROM stay_rooms WHERE stay_id IN (" + in + ") ORDER BY sharing", ids);
        Map<Long, Map<String, Object>> roomById = new HashMap<>();
        for (Map<String, Object> r : rows) {
            Map<String, Object> stay = byId.get(((Number) r.get("stay_id")).longValue());
            if (stay == null) continue;
            roomsOf(stay).add(r);
            roomById.put(((Number) r.get("id")).longValue(), r);
        }
        attachRoomPhotos(roomById);
        for (Map<String, Object> stay : stays) summarise(stay);
    }

    @SuppressWarnings("unchecked")
    private static List<Map<String, Object>> roomsOf(Map<String, Object> stay) {
        return (List<Map<String, Object>>) stay.get("rooms");
    }

    private static void attachRoomPhotos(Map<Long, Map<String, Object>> roomById) {
        if (roomById.isEmpty()) return;
        StringBuilder in = new StringBuilder();
        Object[] ids = new Object[roomById.size()];
        int i = 0;
        for (Long id : roomById.keySet()) { in.append(i == 0 ? "?" : ",?"); ids[i++] = id; }
        for (Map<String, Object> p : Db.query(
                "SELECT room_id, CAST(GROUP_CONCAT(id ORDER BY pos) AS CHAR) AS ids FROM photos "
                + "WHERE owner_type = 'stay' AND room_id IN (" + in + ") GROUP BY room_id", ids)) {
            Map<String, Object> room = roomById.get(((Number) p.get("room_id")).longValue());
            if (room != null) room.put("photo_ids", p.get("ids"));
        }
    }

    private static void summarise(Map<String, Object> stay) {
        BigDecimal minDeposit = null;
        int total = 0;
        for (Map<String, Object> r : roomsOf(stay)) {
            total += ((Number) r.get("rooms_available")).intValue();
            BigDecimal d = (BigDecimal) r.get("deposit");
            if (d != null && (minDeposit == null || d.compareTo(minDeposit) < 0)) minDeposit = d;
        }
        stay.put("min_deposit", minDeposit);
        stay.put("total_rooms", total);
    }

    @SuppressWarnings("unchecked")
    static void save(long stayId, List<Map<String, Object>> rooms) {
        for (Map<String, Object> r : rooms) {
            long roomId = Db.insert("INSERT INTO stay_rooms (stay_id, sharing, rent, rooms_available, room_description, deposit, deposit_refundable, deposit_conditions) VALUES (?,?,?,?,?,?,?,?)",
                                    stayId, r.get("sharing"), r.get("rent"), r.get("rooms"), r.get("description"),
                                    r.get("deposit"), r.get("refundable"), r.get("conditions"));
            List<byte[]> imgs = (List<byte[]>) r.get("images");
            if (imgs != null && !imgs.isEmpty()) Images.saveRoom(stayId, roomId, imgs);
        }
    }
}
