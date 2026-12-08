package vn.news.controller;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import vn.news.util.CsrfToken;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws IOException {
        res.setHeader("Cache-Control", "no-store");
        if (!CsrfToken.isValid(req)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        req.getSession(false).invalidate();
        res.sendRedirect(req.getContextPath() + "/home");
    }
}
