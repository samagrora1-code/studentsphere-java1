package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Serves a stored photo: /img?t=item|stay&id=123 */
@WebServlet("/img")
public class ImageServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        String t = Web.str(req, "t");
        Integer id = Web.intOrNull(Web.str(req, "id"));
        String table = "item".equals(t) ? "items" : "stay".equals(t) ? "stays" : null;
        if (table == null || id == null) { res.sendError(404); return; }
        List<Map<String, Object>> rows = Db.query("SELECT image FROM " + table + " WHERE id = ?", id);
        if (rows.isEmpty() || !(rows.get(0).get("image") instanceof byte[])) { res.sendError(404); return; }
        byte[] data = (byte[]) rows.get(0).get("image");
        res.setContentType("image/jpeg");
        res.setHeader("X-Content-Type-Options", "nosniff");
        res.setHeader("Cache-Control", "private, max-age=86400");
        res.setContentLength(data.length);
        res.getOutputStream().write(data);
    }
}
