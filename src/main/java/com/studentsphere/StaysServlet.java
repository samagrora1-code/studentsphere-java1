package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/stays")
public class StaysServlet extends HttpServlet {
    /** Haversine distance in km. */
    static double km(double lat1, double lng1, double lat2, double lng2) {
        double r = Math.PI / 180;
        double h = Math.pow(Math.sin((lat2 - lat1) * r / 2), 2)
                 + Math.cos(lat1 * r) * Math.cos(lat2 * r) * Math.pow(Math.sin((lng2 - lng1) * r / 2), 2);
        return 12742 * Math.asin(Math.sqrt(h));
    }

    static boolean validPoint(Double lat, Double lng) {
        return lat != null && lng != null && Math.abs(lat) <= 90 && Math.abs(lng) <= 180;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        StringBuilder sql = new StringBuilder(Db.STAYS + " WHERE 1=1");
        List<Object> p = new ArrayList<>();
        String area = Web.str(req, "area");
        if (!area.isEmpty()) { sql.append(" AND area LIKE ?"); p.add("%" + area + "%"); }
        String college = Web.str(req, "college");
        if (!college.isEmpty()) { sql.append(" AND nearby_college LIKE ?"); p.add("%" + college + "%"); }
        String kind = Web.str(req, "kind");
        if (!kind.isEmpty()) { sql.append(" AND kind = ?"); p.add(kind); }
        String facility = Web.str(req, "facility");
        if (!facility.isEmpty()) {
            for (String selectedFacility : facility.split(",")) {
                String f = selectedFacility.trim();
                if (!f.isEmpty()) { sql.append(" AND facilities LIKE ?"); p.add("%" + f + "%"); }
            }
        }

        Integer sharing = Web.intOrNull(Web.str(req, "sharing"));
        if (sharing != null && sharing >= 1 && sharing <= 3) {
            sql.append(" AND EXISTS (SELECT 1 FROM stay_rooms sr WHERE sr.stay_id = stays.id AND sr.sharing = ?)");
            p.add(sharing);
        } else { sharing = null; }
        Integer max = Web.intOrNull(Web.str(req, "max"));
        if (max != null) {
            if (sharing != null) {
                sql.append(" AND EXISTS (SELECT 1 FROM stay_rooms sr WHERE sr.stay_id = stays.id AND sr.sharing = ? AND sr.rent <= ?)");
                p.add(sharing); p.add(max);
            } else { sql.append(" AND (rent <= ? OR EXISTS (SELECT 1 FROM stay_rooms sr WHERE sr.stay_id = stays.id AND sr.rent <= ?))"); p.add(max); p.add(max); }
        }
        Integer deposit = Web.intOrNull(Web.str(req, "deposit"));
        if (deposit != null) {
            sql.append(" AND EXISTS (SELECT 1 FROM stay_rooms sd WHERE sd.stay_id = stays.id AND sd.deposit IS NOT NULL AND sd.deposit <= ?)");
            p.add(deposit);
        }

        String sort = Web.str(req, "sort");
        if ("rent_asc".equals(sort)) {
            sql.append(sharing == null ? " ORDER BY COALESCE((SELECT MIN(sr.rent) FROM stay_rooms sr WHERE sr.stay_id = stays.id), rent) ASC, id DESC" : " ORDER BY (SELECT sr.rent FROM stay_rooms sr WHERE sr.stay_id = stays.id AND sr.sharing = " + sharing + " LIMIT 1) ASC, id DESC");
        } else if ("rent_desc".equals(sort)) {
            sql.append(sharing == null ? " ORDER BY COALESCE((SELECT MIN(sr.rent) FROM stay_rooms sr WHERE sr.stay_id = stays.id), rent) DESC, id DESC" : " ORDER BY (SELECT sr.rent FROM stay_rooms sr WHERE sr.stay_id = stays.id AND sr.sharing = " + sharing + " LIMIT 1) DESC, id DESC");
        } else if ("deposit_asc".equals(sort)) {
            sql.append(" ORDER BY (SELECT MIN(sd.deposit) FROM stay_rooms sd WHERE sd.stay_id = stays.id) ASC, id DESC");
        } else { sql.append(" ORDER BY id DESC"); }

        List<Map<String, Object>> rows = Db.query(sql.toString(), p.toArray());
        Rooms.attach(rows);
        Double lat = Web.dblOrNull(Web.str(req, "lat")), lng = Web.dblOrNull(Web.str(req, "lng"));
        if (validPoint(lat, lng)) {
            for (Map<String, Object> r : rows) {
                Object rlat = r.get("lat"), rlng = r.get("lng");
                if (rlat instanceof Number && rlng instanceof Number) {
                    r.put("dist", km(lat, lng, ((Number) rlat).doubleValue(), ((Number) rlng).doubleValue()));
                }
            }
            if ("distance".equals(sort)) rows.sort(Comparator.comparingDouble(r -> r.get("dist") instanceof Number ? ((Number) r.get("dist")).doubleValue() : Double.MAX_VALUE));
        }
        req.setAttribute("stays", rows);
        Web.view(req, res, "stays");
    }
}
