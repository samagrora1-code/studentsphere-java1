package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/stays")
public class StaysServlet extends HttpServlet {
    private static final Set<String> FACILITIES = Set.of("Wi-Fi", "Food", "Laundry", "Parking", "Housekeeping", "Water Supply", "Security", "Study Area");
    private static final Map<String, String> GENDER = Map.of("Boys", "%Boys", "Girls", "%Girls", "Co-living", "%Co-ed");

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
        if (!area.isEmpty()) { sql.append(" AND (area LIKE ? OR address LIKE ?)"); p.add("%" + area + "%"); p.add("%" + area + "%"); }
        String college = Web.str(req, "college");
        if (!college.isEmpty()) { sql.append(" AND nearby_college LIKE ?"); p.add("%" + college + "%"); }
        String gender = Web.str(req, "gender");
        if (GENDER.containsKey(gender)) { sql.append(" AND kind LIKE ?"); p.add(GENDER.get(gender)); }
        String[] facilities = req.getParameterValues("facility");
        if (facilities != null) {
            for (String f : new LinkedHashSet<>(Arrays.asList(facilities))) {
                if (FACILITIES.contains(f)) { sql.append(" AND FIND_IN_SET(?, facilities) > 0"); p.add(f); }
            }
        }

        // Rent and deposit limits apply to the chosen sharing option, not to the PG as a whole.
        Integer sharing = Web.intOrNull(Web.str(req, "sharing"));
        if (sharing != null && (sharing < 1 || sharing > 3)) sharing = null;
        Integer max = Web.intOrNull(Web.str(req, "max")), maxDep = Web.intOrNull(Web.str(req, "maxdep"));
        StringBuilder rc = new StringBuilder();
        List<Object> rp = new ArrayList<>();
        if (sharing != null) { rc.append(" AND r.sharing = ? AND r.rooms_available > 0"); rp.add(sharing); }
        if (max != null) { rc.append(" AND r.rent <= ?"); rp.add(max); }
        if (maxDep != null) { rc.append(" AND r.deposit IS NOT NULL AND r.deposit <= ?"); rp.add(maxDep); }
        if (rc.length() > 0) {
            String exists = "EXISTS (SELECT 1 FROM stay_rooms r WHERE r.stay_id = stays.id" + rc + ")";
            if (sharing == null && maxDep == null) {
                // Only a rent limit: PGs without sharing details still match on their listed rent.
                sql.append(" AND (").append(exists)
                   .append(" OR (NOT EXISTS (SELECT 1 FROM stay_rooms q WHERE q.stay_id = stays.id) AND rent <= ?))");
                p.addAll(rp);
                p.add(max);
            } else {
                sql.append(" AND ").append(exists);
                p.addAll(rp);
            }
        }

        String sort = Web.str(req, "sort");
        boolean byRent = "rent_asc".equals(sort) || "rent_desc".equals(sort);
        sql.append("rent_asc".equals(sort) ? " ORDER BY min_rent ASC, id DESC"
                 : "rent_desc".equals(sort) ? " ORDER BY min_rent DESC, id DESC" : " ORDER BY id DESC");
        List<Map<String, Object>> rows = Db.query(sql.toString(), p.toArray());
        Rooms.attach(rows);

        Double lat = Web.dblOrNull(Web.str(req, "lat")), lng = Web.dblOrNull(Web.str(req, "lng"));
        if (validPoint(lat, lng)) {
            for (Map<String, Object> r : rows)
                r.put("dist", km(lat, lng, ((Number) r.get("lat")).doubleValue(), ((Number) r.get("lng")).doubleValue()));
            if (!byRent) rows.sort(Comparator.comparingDouble(r -> (Double) r.get("dist")));
        }
        req.setAttribute("stays", rows);
        Web.view(req, res, "stays");
    }
}
