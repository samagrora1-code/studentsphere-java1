package com.studentsphere;

import java.util.*;
import javax.servlet.http.HttpServletRequest;

/** Reads and checks the resource form. Used by both "List an item" and "Edit item". */
final class ItemForm {
    static final Set<String> TYPES = Set.of("Sale", "Donation", "Exchange");
    static final Set<String> CONDITIONS = Set.of("New", "Like New", "Good");
    static final Set<String> CATEGORIES = Set.of("Books", "Stationery", "Electronics", "Other");

    String error, name, category, type, cond, phone, description, area;
    Integer price;
    Double lat, lng;
    List<byte[]> images = new ArrayList<>();

    static ItemForm parse(HttpServletRequest req) {
        ItemForm f = new ItemForm();
        f.name = Web.str(req, "name"); f.category = Web.str(req, "category"); f.type = Web.str(req, "type");
        f.cond = Web.str(req, "cond"); f.phone = Web.str(req, "phone"); f.description = Web.str(req, "description");
        f.area = Web.str(req, "area");
        f.lat = Web.dblOrNull(Web.str(req, "newLat")); f.lng = Web.dblOrNull(Web.str(req, "newLng"));
        f.price = Web.intOrNull(Web.str(req, "price"));
        String error = null;
        if (f.name.isEmpty() || f.name.length() > 120) error = "Enter an item name up to 120 characters.";
        else if (!CATEGORIES.contains(f.category) || !TYPES.contains(f.type) || !CONDITIONS.contains(f.cond)) error = "Choose a valid category, type and condition.";
        else if (f.price == null || f.price < 0 || f.price > 10_000_000) error = "Enter a price of 0 or more.";
        else if (!f.phone.matches("\\d{10}")) error = "Enter a 10-digit phone number.";
        else if (f.description.length() > 1000) error = "The description is too long (1000 characters at most).";
        else if (f.area.length() > 80) error = "The area is too long (80 characters at most).";
        else if ((f.lat == null) != (f.lng == null) || (f.lat != null && !StaysServlet.validPoint(f.lat, f.lng)))
            error = "The map location is not valid. Click the map again, or clear the location.";
        if (error == null) {
            try { f.images = Images.parseAll(req.getParameterValues("image")); }
            catch (IllegalArgumentException e) { error = e.getMessage(); }
        }
        if (f.type.equals("Donation")) f.price = 0;
        f.error = error;
        return f;
    }

    static Map<String, String> echo(HttpServletRequest req) {
        Map<String, String> m = new LinkedHashMap<>();
        for (String k : List.of("name", "category", "type", "cond", "price", "phone", "description", "area", "newLat", "newLng")) {
            String v = req.getParameter(k);
            if (v != null) m.put(k, v);
        }
        return m;
    }

    static Map<String, String> fromItem(Map<String, Object> it) {
        Map<String, String> m = new LinkedHashMap<>();
        String[][] pairs = {{"name", "name"}, {"category", "category"}, {"type", "type"}, {"cond", "cond"},
                            {"price", "price"}, {"phone", "phone"}, {"description", "description"},
                            {"area", "area"}, {"newLat", "lat"}, {"newLng", "lng"}};
        for (String[] p : pairs) if (it.get(p[1]) != null) m.put(p[0], String.valueOf(it.get(p[1])));
        return m;
    }
}
