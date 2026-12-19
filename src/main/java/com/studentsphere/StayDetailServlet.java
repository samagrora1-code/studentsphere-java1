package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** PG details page: /stays/view?id=123 */
@WebServlet("/stays/view")
public class StayDetailServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Integer id = Web.intOrNull(Web.str(req, "id"));
        if (id == null) { res.sendError(404); return; }
        List<Map<String, Object>> rows = Db.query(Db.STAYS + " WHERE id = ?", id);
        if (rows.isEmpty()) { res.sendError(404); return; }
        Rooms.attach(rows);
        req.setAttribute("s", rows.get(0));
        Web.view(req, res, "stay-view");
    }
}
