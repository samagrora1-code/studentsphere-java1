package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/items")
public class ItemsServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        StringBuilder sql = new StringBuilder(Db.ITEMS + " WHERE 1=1");
        List<Object> p = new ArrayList<>();
        String q = Web.str(req, "q");
        if (!q.isEmpty()) { sql.append(" AND (name LIKE ? OR category LIKE ?)"); p.add("%" + q + "%"); p.add("%" + q + "%"); }
        String type = Web.str(req, "type");
        if (ItemForm.TYPES.contains(type)) { sql.append(" AND item_type = ?"); p.add(type); }
        String cond = Web.str(req, "cond");
        if (ItemForm.CONDITIONS.contains(cond)) { sql.append(" AND item_condition = ?"); p.add(cond); }
        Integer max = Web.intOrNull(Web.str(req, "max"));
        if (max != null) { sql.append(" AND price <= ?"); p.add(max); }
        sql.append(" ORDER BY id DESC");
        req.setAttribute("items", Db.query(sql.toString(), p.toArray()));
        Web.view(req, res, "items");
    }
}
