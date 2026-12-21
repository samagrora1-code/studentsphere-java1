package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** "List Resources" page: add an item to the Resource Exchange. */
@WebServlet("/items/new")
public class NewItemServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        if (Web.user(req) == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        Web.view(req, res, "item-new");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        ItemForm f = ItemForm.parse(req);
        if (f.error != null) {
            req.setAttribute("error", f.error);
            req.setAttribute("form", ItemForm.echo(req));
            Web.view(req, res, "item-new");
            return;
        }
        long id = Db.insert("INSERT INTO items (user_id, name, category, item_type, item_condition, price, phone, description, area, lat, lng) VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                            user.get("id"), f.name, f.category, f.type, f.cond, f.price, f.phone,
                            f.description.isEmpty() ? null : f.description,
                            f.area.isEmpty() ? null : f.area, f.lat, f.lng);
        Images.save("item", id, f.images);
        res.sendRedirect(req.getContextPath() + "/items");
    }
}
