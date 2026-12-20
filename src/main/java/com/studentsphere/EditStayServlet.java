package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Edit a PG: details, rent, rooms and sharing options, description, photos, amenities and location. */
@WebServlet("/stays/edit")
public class EditStayServlet extends HttpServlet {
    private static Map<String, Object> load(Integer id) {
        if (id == null) return null;
        List<Map<String, Object>> rows = Db.query(Db.STAYS + " WHERE id = ?", id);
        if (rows.isEmpty()) return null;
        Rooms.attach(rows);
        return rows.get(0);
    }

    private static List<Long> ids(String sql, Object... params) {
        List<Long> out = new ArrayList<>();
        for (Map<String, Object> r : Db.query(sql, params)) out.add(((Number) r.get("id")).longValue());
        return out;
    }

    private static Set<Long> parseIds(String[] raw) {
        Set<Long> out = new HashSet<>();
        if (raw != null) for (String s : raw) { try { out.add(Long.valueOf(s)); } catch (NumberFormatException e) { /* ignore */ } }
        return out;
    }

    private void showForm(HttpServletRequest req, HttpServletResponse res, Map<String, Object> stay, Map<String, String> form)
            throws ServletException, IOException {
        req.setAttribute("stay", stay);
        req.setAttribute("form", form);
        req.setAttribute("isEdit", true);
        req.setAttribute("action", "/stays/edit");
        Web.view(req, res, "stay-form");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> stay = load(Web.intOrNull(Web.str(req, "id")));
        if (stay == null) { res.sendError(404); return; }
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        if (!Web.canEdit(user, stay.get("user_id"))) { res.sendError(403); return; }
        showForm(req, res, stay, StayForm.fromStay(stay));
    }

    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> stay = load(Web.intOrNull(Web.str(req, "id")));
        if (stay == null) { res.sendError(404); return; }
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        if (!Web.canEdit(user, stay.get("user_id"))) { res.sendError(403); return; }
        long id = ((Number) stay.get("id")).longValue();

        StayForm f = StayForm.parse(req);
        Set<Long> removeAll = parseIds(req.getParameterValues("removePhoto"));

        // Existing photos and rooms (only ids that really belong to this PG can be removed)
        List<Long> existingStay = ids("SELECT id FROM photos WHERE owner_type = 'stay' AND owner_id = ? AND room_id IS NULL", id);
        Set<Long> removeStay = new HashSet<>(removeAll);
        removeStay.retainAll(existingStay);
        Map<Integer, Long> roomIdBySharing = new HashMap<>();
        for (Map<String, Object> r : (List<Map<String, Object>>) stay.get("rooms"))
            roomIdBySharing.put(((Number) r.get("sharing")).intValue(), ((Number) r.get("id")).longValue());

        String error = f.error;
        if (error == null && existingStay.size() - removeStay.size() + f.images.size() > 4)
            error = "A PG can have at most 4 photos. Tick Remove on some existing photos first.";
        Map<Integer, Set<Long>> removeRoom = new HashMap<>();
        if (error == null) {
            for (Map<String, Object> room : f.rooms) {
                int sharing = (Integer) room.get("sharing");
                Long roomId = roomIdBySharing.get(sharing);
                List<Long> existing = roomId == null ? new ArrayList<Long>() : ids("SELECT id FROM photos WHERE room_id = ?", roomId);
                Set<Long> rm = new HashSet<>(removeAll);
                rm.retainAll(existing);
                removeRoom.put(sharing, rm);
                int fresh = ((List<byte[]>) room.get("images")).size();
                if (existing.size() - rm.size() + fresh > 2) { error = "Each room option can have at most 2 photos (" + sharing + " Sharing)."; break; }
            }
        }
        if (error != null) {
            req.setAttribute("error", error);
            showForm(req, res, stay, StayForm.echo(req));
            return;
        }

        Db.update("UPDATE stays SET name = ?, owner_name = ?, owner_email = ?, area = ?, address = ?, nearby_college = ?, description = ?, nearby_notes = ?, rules = ?, facilities = ?, kind = ?, rent = ?, lat = ?, lng = ?, phone = ?, maps_link = ? WHERE id = ?",
                  f.name, f.owner, f.email.isEmpty() ? null : f.email, f.area,
                  f.address.isEmpty() ? null : f.address, f.college.isEmpty() ? null : f.college,
                  f.description.isEmpty() ? null : f.description, f.notes.isEmpty() ? null : f.notes,
                  f.rules.isEmpty() ? null : f.rules, f.facilities.isEmpty() ? null : f.facilities,
                  f.kind, f.legacyRent, f.lat, f.lng, f.phone, f.mapsLink.isEmpty() ? null : f.mapsLink, id);

        for (Long r : removeStay) Db.update("DELETE FROM photos WHERE id = ? AND owner_type = 'stay' AND owner_id = ? AND room_id IS NULL", r, id);
        Images.save("stay", id, f.images, Images.nextPos("stay", id));

        Set<Integer> kept = new HashSet<>();
        for (Map<String, Object> room : f.rooms) {
            int sharing = (Integer) room.get("sharing");
            kept.add(sharing);
            Long roomId = roomIdBySharing.get(sharing);
            if (roomId == null) {
                roomId = Db.insert("INSERT INTO stay_rooms (stay_id, sharing, rent, rooms_available, room_description, deposit, deposit_refundable, deposit_conditions) VALUES (?,?,?,?,?,?,?,?)",
                                   id, sharing, room.get("rent"), room.get("rooms"), room.get("description"),
                                   room.get("deposit"), room.get("refundable"), room.get("conditions"));
            } else {
                Db.update("UPDATE stay_rooms SET rent = ?, rooms_available = ?, room_description = ?, deposit = ?, deposit_refundable = ?, deposit_conditions = ? WHERE id = ? AND stay_id = ?",
                          room.get("rent"), room.get("rooms"), room.get("description"),
                          room.get("deposit"), room.get("refundable"), room.get("conditions"), roomId, id);
            }
            for (Long r : removeRoom.getOrDefault(sharing, Set.of()))
                Db.update("DELETE FROM photos WHERE id = ? AND room_id = ?", r, roomId);
            List<byte[]> fresh = (List<byte[]>) room.get("images");
            if (!fresh.isEmpty()) Images.saveRoom(id, roomId, fresh, Images.nextRoomPos(roomId));
        }
        // Sharing options that were unticked are removed together with their photos.
        for (Map.Entry<Integer, Long> e : roomIdBySharing.entrySet()) {
            if (kept.contains(e.getKey())) continue;
            Db.update("DELETE FROM photos WHERE room_id = ?", e.getValue());
            Db.update("DELETE FROM stay_rooms WHERE id = ? AND stay_id = ?", e.getValue(), id);
        }
        res.sendRedirect(req.getContextPath() + "/stays/view?id=" + id);
    }
}
