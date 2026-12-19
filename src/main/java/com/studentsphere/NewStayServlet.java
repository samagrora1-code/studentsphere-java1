package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

/** "List your PG" page for owners: name, owner, mobile, address, map location and up to 4 photos. */
@WebServlet("/stays/new")
public class NewStayServlet extends HttpServlet {
    private static final Set<String> KINDS = Set.of("PG Boys", "PG Girls", "PG Co-ed", "Hostel Boys", "Hostel Girls");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        if (Web.user(req) == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        Web.view(req, res, "stay-new");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        Map<String, Object> user = Web.user(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String name = Web.str(req, "name"), owner = Web.str(req, "owner"), phone = Web.str(req, "phone");
        String email = Web.str(req, "email").toLowerCase();
        String area = Web.str(req, "area"), address = Web.str(req, "address"), kind = Web.str(req, "kind");
        Integer rent = Web.intOrNull(Web.str(req, "rent"));
        Double lat = Web.dblOrNull(Web.str(req, "newLat")), lng = Web.dblOrNull(Web.str(req, "newLng"));

        String error = null;
        if (name.isEmpty() || name.length() > 120) error = "Enter the PG name (up to 120 characters).";
        else if (owner.isEmpty() || owner.length() > 80) error = "Enter the owner's name (up to 80 characters).";
        else if (!phone.matches("\\d{10}")) error = "Enter a 10-digit mobile number.";
        else if (!email.isEmpty() && (email.length() > 120 || !email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+"))) error = "Enter a valid email, or leave it empty.";
        else if (area.isEmpty() || area.length() > 80) error = "Enter the area, for example HSR Layout.";
        else if (address.length() > 200) error = "The address is too long (200 characters at most).";
        else if (!KINDS.contains(kind)) error = "Choose a valid type.";
        else if (rent == null || rent < 1 || rent > 1_000_000) error = "Enter the monthly rent.";
        else if (!StaysServlet.validPoint(lat, lng)) error = "Click the map to mark the PG location.";

        List<byte[]> images = new ArrayList<>();
        if (error == null) {
            try { images = Images.parseAll(req.getParameterValues("image")); }
            catch (IllegalArgumentException e) { error = e.getMessage(); }
        }
        if (error != null) { req.setAttribute("error", error); Web.view(req, res, "stay-new"); return; }

        long id = Db.insert("INSERT INTO stays (user_id, name, owner_name, owner_email, area, address, kind, rent, lat, lng, phone) VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                            user.get("id"), name, owner, email.isEmpty() ? null : email, area, address.isEmpty() ? null : address, kind, rent, lat, lng, phone);
        Images.save("stay", id, images);
        res.sendRedirect(req.getContextPath() + "/stays");
    }
}
