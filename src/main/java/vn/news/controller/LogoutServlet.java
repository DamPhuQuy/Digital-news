package vn.news.controller;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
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
