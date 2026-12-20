package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** "List your PG": details, facilities, 1/2/3 sharing options, location and photos. */
@WebServlet("/stays/new")
public class NewStayServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        if (Web.user(req) == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        req.setAttribute("action", "/stays/new");
        Web.view(req, res, "stay-form");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        StayForm f = StayForm.parse(req);
        if (f.error != null) {
            req.setAttribute("error", f.error);
            req.setAttribute("form", StayForm.echo(req));
            req.setAttribute("action", "/stays/new");
            Web.view(req, res, "stay-form");
            return;
        }
        long id = Db.insert("INSERT INTO stays (user_id, name, owner_name, owner_email, area, address, nearby_college, description, nearby_notes, rules, facilities, kind, rent, lat, lng, phone, maps_link) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                            user.get("id"), f.name, f.owner, f.email.isEmpty() ? null : f.email, f.area,
                            f.address.isEmpty() ? null : f.address, f.college.isEmpty() ? null : f.college,
                            f.description.isEmpty() ? null : f.description, f.notes.isEmpty() ? null : f.notes,
                            f.rules.isEmpty() ? null : f.rules, f.facilities.isEmpty() ? null : f.facilities,
                            f.kind, f.legacyRent, f.lat, f.lng, f.phone, f.mapsLink.isEmpty() ? null : f.mapsLink);
        Rooms.save(id, f.rooms);
        Images.save("stay", id, f.images);
        res.sendRedirect(req.getContextPath() + "/stays/view?id=" + id);
    }
}
