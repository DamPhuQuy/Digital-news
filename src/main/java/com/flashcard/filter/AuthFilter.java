package com.flashcard.filter;

import com.flashcard.model.User;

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

/**
 * Filter bảo vệ các đường dẫn yêu cầu đăng nhập (quản lý bộ thẻ, thêm thẻ, trang cá nhân).
 */
@WebFilter(filterName = "AuthFilter", urlPatterns = {
    "/profile",
    "/decks/create",
    "/decks/edit",
    "/decks/delete",
    "/cards/create",
    "/cards/edit",
    "/cards/delete"
})
public class AuthFilter implements Filter {

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);

        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            // Lưu lại URL trước đó để redirect sau khi đăng nhập thành công
            String targetUrl = req.getRequestURI();
            if (req.getQueryString() != null) {
                targetUrl += "?" + req.getQueryString();
            }
            req.getSession(true).setAttribute("redirectAfterLogin", targetUrl);
            resp.sendRedirect(req.getContextPath() + "/login?message=auth_required");
            return;
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {
    }
}
