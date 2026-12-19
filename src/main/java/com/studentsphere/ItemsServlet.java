package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/items")
public class ItemsServlet extends HttpServlet {
    private static final Set<String> TYPES = Set.of("Sale", "Donation", "Exchange");
    private static final Set<String> CONDITIONS = Set.of("New", "Like New", "Good");
    private static final Set<String> CATEGORIES = Set.of("Books", "Stationery", "Electronics", "Other");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        StringBuilder sql = new StringBuilder(Db.ITEMS + " WHERE 1=1");
        List<Object> p = new ArrayList<>();
        String q = Web.str(req, "q");
        if (!q.isEmpty()) { sql.append(" AND (name LIKE ? OR category LIKE ?)"); p.add("%" + q + "%"); p.add("%" + q + "%"); }
        String type = Web.str(req, "type");
        if (TYPES.contains(type)) { sql.append(" AND item_type = ?"); p.add(type); }
        String cond = Web.str(req, "cond");
        if (CONDITIONS.contains(cond)) { sql.append(" AND item_condition = ?"); p.add(cond); }
        Integer max = Web.intOrNull(Web.str(req, "max"));
        if (max != null) { sql.append(" AND price <= ?"); p.add(max); }
        sql.append(" ORDER BY id DESC");
        req.setAttribute("items", Db.query(sql.toString(), p.toArray()));
        Web.view(req, res, "items");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String name = Web.str(req, "name"), category = Web.str(req, "category");
        String type = Web.str(req, "type"), cond = Web.str(req, "cond"), phone = Web.str(req, "phone");
        Integer price = Web.intOrNull(Web.str(req, "price"));
        String error = null;
        if (name.isEmpty() || name.length() > 120) error = "Enter an item name up to 120 characters.";
        else if (!CATEGORIES.contains(category) || !TYPES.contains(type) || !CONDITIONS.contains(cond)) error = "Choose a valid category, type and condition.";
        else if (price == null || price < 0 || price > 10_000_000) error = "Enter a price of 0 or more.";
        else if (!phone.matches("\\d{10}")) error = "Enter a 10-digit phone number.";
        List<byte[]> images = new ArrayList<>();
        if (error == null) {
            try { images = Images.parseAll(req.getParameterValues("image")); }
            catch (IllegalArgumentException e) { error = e.getMessage(); }
        }
        if (error != null) { req.setAttribute("error", error); doGet(req, res); return; }
        if (type.equals("Donation")) price = 0;
        long id = Db.insert("INSERT INTO items (user_id, name, category, item_type, item_condition, price, phone) VALUES (?,?,?,?,?,?,?)",
                            user.get("id"), name, category, type, cond, price, phone);
        Images.save("item", id, images);
        res.sendRedirect(req.getContextPath() + "/items");
    }
}
