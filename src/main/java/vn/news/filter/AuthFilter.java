package vn.news.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import vn.news.model.bean.User;
import vn.news.util.CsrfToken;

@WebFilter({"/reporter/*", "/admin/*", "/home", "/article"})
public class AuthFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        // The shared header can contain the signed-in user's logout token.
        res.setHeader("Cache-Control", "no-store");

        String path = req.getServletPath();
        if ("/home".equals(path) || "/article".equals(path)) {
            chain.doFilter(req, res);
            return;
        }

        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("currentUser") instanceof User user)) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String role = path.equals("/admin") || path.startsWith("/admin/") ? User.ADMIN : User.REPORTER;
        if (!role.equals(user.getRole()) || ("POST".equals(req.getMethod()) && !CsrfToken.isValid(req))) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        chain.doFilter(req, res);
    }
}
