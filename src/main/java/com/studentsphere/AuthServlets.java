package com.studentsphere;

import java.io.IOException;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

public class AuthServlets {
    private AuthServlets() {}

    @WebServlet("/login")
    public static class Login extends HttpServlet {
        @Override
        protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
            Web.view(req, res, "login");
        }

        @Override
        protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
            String email = Web.str(req, "email").toLowerCase();
            String password = req.getParameter("password") == null ? "" : req.getParameter("password");
            List<Map<String, Object>> rows = Db.query("SELECT id, name, pass_hash, is_admin FROM users WHERE email = ?", email);
            if (!rows.isEmpty() && Passwords.verify(password, (String) rows.get(0).get("pass_hash"))) {
                boolean admin = ((Number) rows.get(0).get("is_admin")).intValue() == 1;
                Web.logIn(req, rows.get(0).get("id"), rows.get(0).get("name"), admin);
                res.sendRedirect(req.getContextPath() + "/");
            } else {
                req.setAttribute("error", "Wrong email or password.");
                Web.view(req, res, "login");
            }
        }
    }

    @WebServlet("/register")
    public static class Register extends HttpServlet {
        @Override
        protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
            Web.view(req, res, "register");
        }

        @Override
        protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
            String name = Web.str(req, "name"), email = Web.str(req, "email").toLowerCase();
            String password = req.getParameter("password") == null ? "" : req.getParameter("password");
            String error = null;
            if (name.isEmpty() || name.length() > 60) error = "Enter your name (up to 60 characters).";
            else if (!email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+") || email.length() > 120) error = "Enter a valid email.";
            else if (password.length() < 8) error = "Password must be at least 8 characters.";
            else if (!Db.query("SELECT id FROM users WHERE email = ?", email).isEmpty()) error = "That email is already registered.";
            if (error != null) { req.setAttribute("error", error); Web.view(req, res, "register"); return; }
            Db.update("INSERT INTO users (name, email, pass_hash) VALUES (?,?,?)", name, email, Passwords.hash(password));
            Object id = Db.query("SELECT id FROM users WHERE email = ?", email).get(0).get("id");
            Web.logIn(req, id, name, false);
            res.sendRedirect(req.getContextPath() + "/");
        }
    }

    @WebServlet("/logout")
    public static class Logout extends HttpServlet {
        @Override
        protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
            HttpSession s = req.getSession(false);
            if (s != null) s.invalidate();
            res.sendRedirect(req.getContextPath() + "/");
        }
    }
}
