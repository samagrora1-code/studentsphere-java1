package com.studentsphere;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        req.setAttribute("itemCount", Db.query("SELECT COUNT(*) AS n FROM items").get(0).get("n"));
        req.setAttribute("freeCount", Db.query("SELECT COUNT(*) AS n FROM items WHERE price = 0").get(0).get("n"));
        req.setAttribute("stayCount", Db.query("SELECT COUNT(*) AS n FROM stays").get(0).get("n"));
        req.setAttribute("fresh", Db.query(Db.ITEMS + " ORDER BY id DESC LIMIT 4"));
        java.util.List<java.util.Map<String, Object>> popular = Db.query(Db.STAYS + " ORDER BY id DESC LIMIT 3");
        Rooms.attach(popular);
        req.setAttribute("popular", popular);
        Web.view(req, res, "home");
    }
}
