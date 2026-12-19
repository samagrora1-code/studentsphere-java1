package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Deletes an item or a stay. Allowed for its owner, or for an admin. */
@WebServlet("/delete")
public class DeleteServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String type = Web.str(req, "type");
        Integer id = Web.intOrNull(Web.str(req, "id"));
        String table = "item".equals(type) ? "items" : "stay".equals(type) ? "stays" : null;
        if (table == null || id == null) { res.sendError(400); return; }
        String back = req.getContextPath() + ("item".equals(type) ? "/items" : "/stays");

        List<Map<String, Object>> rows = Db.query("SELECT user_id FROM " + table + " WHERE id = ?", id);
        if (rows.isEmpty()) { res.sendRedirect(back); return; }
        Object owner = rows.get(0).get("user_id");
        boolean admin = Boolean.TRUE.equals(user.get("admin"));
        boolean mine = owner != null
            && ((Number) owner).longValue() == ((Number) user.get("id")).longValue();
        if (!admin && !mine) { res.sendError(403); return; }

        if ("stay".equals(type)) Db.update("DELETE FROM stay_rooms WHERE stay_id = ?", id);
        Db.update("DELETE FROM photos WHERE owner_type = ? AND owner_id = ?", type, id);
        Db.update("DELETE FROM " + table + " WHERE id = ?", id);
        res.sendRedirect(back);
    }
}
