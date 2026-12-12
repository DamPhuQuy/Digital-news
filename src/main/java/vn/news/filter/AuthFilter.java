package vn.news.filter;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import vn.news.model.bean.User;
import vn.news.util.CsrfToken;

@WebFilter({"/reporter/*", "/admin/*", "/home", "/article", "/login", "/logout"})
public class AuthFilter implements Filter {
    @Override
    public void init(FilterConfig filterConfig) {}

    @Override
    public void destroy() {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        res.setCharacterEncoding("UTF-8");
        // The shared header can contain the signed-in user's logout token.
        res.setHeader("Cache-Control", "no-store");

        String path = req.getServletPath();
        if ("/home".equals(path) || "/article".equals(path) || "/login".equals(path) || "/logout".equals(path)) {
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
