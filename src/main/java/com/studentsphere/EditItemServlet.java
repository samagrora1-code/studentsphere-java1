package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** Edit a resource: name, price, category, description, condition and photos. */
@WebServlet("/items/edit")
public class EditItemServlet extends HttpServlet {
    private static Map<String, Object> load(Integer id) {
        if (id == null) return null;
        List<Map<String, Object>> rows = Db.query(Db.ITEMS + " WHERE id = ?", id);
        return rows.isEmpty() ? null : rows.get(0);
    }

    private void showForm(HttpServletRequest req, HttpServletResponse res, Map<String, Object> item, Map<String, String> form)
            throws ServletException, IOException {
        req.setAttribute("item", item);
        req.setAttribute("form", form);
        Web.view(req, res, "item-edit");
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> item = load(Web.intOrNull(Web.str(req, "id")));
        if (item == null) { res.sendError(404); return; }
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        if (!Web.canEdit(user, item.get("user_id"))) { res.sendError(403); return; }
        showForm(req, res, item, ItemForm.fromItem(item));
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> item = load(Web.intOrNull(Web.str(req, "id")));
        if (item == null) { res.sendError(404); return; }
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        if (!Web.canEdit(user, item.get("user_id"))) { res.sendError(403); return; }
        long id = ((Number) item.get("id")).longValue();

        ItemForm f = ItemForm.parse(req);
        List<Long> existing = new ArrayList<>();
        for (Map<String, Object> r : Db.query("SELECT id FROM photos WHERE owner_type = 'item' AND owner_id = ?", id))
            existing.add(((Number) r.get("id")).longValue());
        Set<Long> remove = new HashSet<>();
        String[] raw = req.getParameterValues("removePhoto");
        if (raw != null) for (String s : raw) { try { remove.add(Long.valueOf(s)); } catch (NumberFormatException e) { /* ignore */ } }
        remove.retainAll(existing);

        String error = f.error;
        if (error == null && existing.size() - remove.size() + f.images.size() > 4)
            error = "An item can have at most 4 photos. Tick Remove on some existing photos first.";
        if (error != null) {
            req.setAttribute("error", error);
            showForm(req, res, item, ItemForm.echo(req));
            return;
        }
        Db.update("UPDATE items SET name = ?, category = ?, item_type = ?, item_condition = ?, price = ?, phone = ?, description = ?, area = ?, lat = ?, lng = ? WHERE id = ?",
                  f.name, f.category, f.type, f.cond, f.price, f.phone, f.description.isEmpty() ? null : f.description,
                  f.area.isEmpty() ? null : f.area, f.lat, f.lng, id);
        for (Long r : remove) Db.update("DELETE FROM photos WHERE id = ? AND owner_type = 'item' AND owner_id = ?", r, id);
        Images.save("item", id, f.images, Images.nextPos("item", id));
        res.sendRedirect(req.getContextPath() + "/items");
    }
}
