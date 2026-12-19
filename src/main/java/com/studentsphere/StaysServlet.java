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
        Integer max = Web.intOrNull(Web.str(req, "max"));
        if (max != null) { sql.append(" AND rent <= ?"); p.add(max); }
        sql.append(" ORDER BY id DESC");
        List<Map<String, Object>> rows = Db.query(sql.toString(), p.toArray());

        Rooms.attach(rows);
        Double lat = Web.dblOrNull(Web.str(req, "lat")), lng = Web.dblOrNull(Web.str(req, "lng"));
        if (validPoint(lat, lng)) {
            for (Map<String, Object> r : rows)
                r.put("dist", km(lat, lng, ((Number) r.get("lat")).doubleValue(), ((Number) r.get("lng")).doubleValue()));
            rows.sort(Comparator.comparingDouble(r -> (Double) r.get("dist")));
        }
        req.setAttribute("stays", rows);
        Web.view(req, res, "stays");
    }
}
