package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Resource details page: /items/view?id=123 (full description, photos, location, contact). */
@WebServlet("/items/view")
public class ItemDetailServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Integer id = Web.intOrNull(Web.str(req, "id"));
        if (id == null) { res.sendError(404); return; }
        List<Map<String, Object>> rows = Db.query(Db.ITEMS + " WHERE id = ?", id);
        if (rows.isEmpty()) { res.sendError(404); return; }
        Map<String, Object> item = rows.get(0);
        if (item.get("user_id") != null) {
            List<Map<String, Object>> u = Db.query("SELECT name FROM users WHERE id = ?", item.get("user_id"));
            if (!u.isEmpty()) req.setAttribute("sellerName", u.get(0).get("name"));
        }
        req.setAttribute("it", item);
        Web.view(req, res, "item-view");
    }
}
