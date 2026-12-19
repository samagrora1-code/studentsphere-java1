package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/stays")
public class StaysServlet extends HttpServlet {
    private static final Set<String> KINDS = Set.of("PG Boys", "PG Girls", "PG Co-ed", "Hostel Boys", "Hostel Girls");

    /** Haversine distance in km. */
    static double km(double lat1, double lng1, double lat2, double lng2) {
        double r = Math.PI / 180;
        double h = Math.pow(Math.sin((lat2 - lat1) * r / 2), 2)
                 + Math.cos(lat1 * r) * Math.cos(lat2 * r) * Math.pow(Math.sin((lng2 - lng1) * r / 2), 2);
        return 12742 * Math.asin(Math.sqrt(h));
    }

    private static boolean validPoint(Double lat, Double lng) {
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

        Double lat = Web.dblOrNull(Web.str(req, "lat")), lng = Web.dblOrNull(Web.str(req, "lng"));
        if (validPoint(lat, lng)) {
            for (Map<String, Object> r : rows)
                r.put("dist", km(lat, lng, ((Number) r.get("lat")).doubleValue(), ((Number) r.get("lng")).doubleValue()));
            rows.sort(Comparator.comparingDouble(r -> (Double) r.get("dist")));
        }
        req.setAttribute("stays", rows);
        Web.view(req, res, "stays");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String name = Web.str(req, "name"), area = Web.str(req, "area"), kind = Web.str(req, "kind"), phone = Web.str(req, "phone");
        Integer rent = Web.intOrNull(Web.str(req, "rent"));
        Double lat = Web.dblOrNull(Web.str(req, "newLat")), lng = Web.dblOrNull(Web.str(req, "newLng"));
        String error = null;
        if (name.isEmpty() || name.length() > 120 || area.isEmpty() || area.length() > 80) error = "Enter a name and an area.";
        else if (!KINDS.contains(kind)) error = "Choose a valid type.";
        else if (rent == null || rent < 1 || rent > 1_000_000) error = "Enter the monthly rent.";
        else if (!validPoint(lat, lng)) error = "Click the map to set the location first.";
        else if (!phone.isEmpty() && !phone.matches("\\d{10}")) error = "Phone must be 10 digits, or leave it empty.";
        List<byte[]> images = new ArrayList<>();
        if (error == null) {
            try { images = Images.parseAll(req.getParameterValues("image")); }
            catch (IllegalArgumentException e) { error = e.getMessage(); }
        }
        if (error != null) { req.setAttribute("error", error); doGet(req, res); return; }
        long id = Db.insert("INSERT INTO stays (user_id, name, area, kind, rent, lat, lng, phone) VALUES (?,?,?,?,?,?,?,?)",
                            user.get("id"), name, area, kind, rent, lat, lng, phone.isEmpty() ? null : phone);
        Images.save("stay", id, images);
        res.sendRedirect(req.getContextPath() + "/stays");
    }
}
