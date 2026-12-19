package com.studentsphere;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;
import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;

/** Sets UTF-8 and protects every POST with a per-session CSRF token. */
@WebFilter("/*")
public class AppFilter implements Filter {
    @Override
    public void doFilter(ServletRequest rq, ServletResponse rs, FilterChain chain) throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) rq;
        HttpServletResponse res = (HttpServletResponse) rs;
        req.setCharacterEncoding("UTF-8");
        String support = System.getenv("SUPPORT_EMAIL");
        if (support != null && !support.isBlank()) req.setAttribute("supportEmail", support.trim());
        HttpSession session = req.getSession(true);
        if (session.getAttribute("csrf") == null) {
            byte[] b = new byte[24];
            new SecureRandom().nextBytes(b);
            session.setAttribute("csrf", Base64.getUrlEncoder().withoutPadding().encodeToString(b));
        }
        if ("POST".equals(req.getMethod())) {
            String sent = req.getParameter("csrf");
            byte[] expected = ((String) session.getAttribute("csrf")).getBytes(StandardCharsets.UTF_8);
            if (sent == null || !MessageDigest.isEqual(expected, sent.getBytes(StandardCharsets.UTF_8))) {
                res.sendError(403, "Invalid form token. Go back, refresh and try again.");
                return;
            }
        }
        chain.doFilter(rq, rs);
    }
}
