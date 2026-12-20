package com.studentsphere;

import java.io.IOException;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.*;

final class Web {
    private Web() {}

    static String str(HttpServletRequest r, String name) {
        String v = r.getParameter(name);
        return v == null ? "" : v.trim();
    }

    static Integer intOrNull(String v) {
        try { return Integer.valueOf(v); } catch (NumberFormatException e) { return null; }
    }

    static Double dblOrNull(String v) {
        try {
            double d = Double.parseDouble(v);
            return Double.isFinite(d) ? d : null;
        } catch (NumberFormatException e) { return null; }
    }

    @SuppressWarnings("unchecked")
    static Map<String, Object> user(HttpServletRequest r) {
        HttpSession s = r.getSession(false);
        return s == null ? null : (Map<String, Object>) s.getAttribute("user");
    }

    /** The owner of a listing, or an admin, may edit or delete it. */
    static boolean canEdit(Map<String, Object> user, Object ownerId) {
        if (user == null) return false;
        if (Boolean.TRUE.equals(user.get("admin"))) return true;
        return ownerId != null && ((Number) ownerId).longValue() == ((Number) user.get("id")).longValue();
    }

    static void view(HttpServletRequest req, HttpServletResponse res, String jsp) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/jsp/" + jsp + ".jsp").forward(req, res);
    }

    static void logIn(HttpServletRequest req, Object id, Object name, boolean admin) {
        req.getSession(true);
        req.changeSessionId(); // new session id after login
        req.getSession().setAttribute("user", Map.of("id", id, "name", name, "admin", admin));
    }
}
