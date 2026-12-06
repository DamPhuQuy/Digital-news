package vn.news.controller;

import jakarta.el.ELProcessor;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;
import vn.news.model.bo.CategoryBO;

@WebServlet("/admin/categories/*")
public class CategoryServlet extends HttpServlet {
    private final CategoryBO categories = new CategoryBO();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        Object user = session == null ? null : session.getAttribute("currentUser");
        if (user == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        ELProcessor el = new ELProcessor();
        el.defineBean("user", user);
        if (!"ADMIN".equals(el.getValue("user.role", String.class))) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        res.setHeader("Cache-Control", "no-store");
        super.service(req, res);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String path = req.getPathInfo();
        if (path == null || "/".equals(path)) {
            showPage(req, res);
        } else if ("/save".equals(path) || "/delete".equals(path)) {
            res.setHeader("Allow", "POST");
            res.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
        } else {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String path = req.getPathInfo();
        if (path == null || "/".equals(path)) {
            res.setHeader("Allow", "GET, HEAD");
            res.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        boolean save = "/save".equals(path);
        if (!save && !"/delete".equals(path)) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Object token = req.getSession(false).getAttribute("csrfToken");
        if (!(token instanceof String expected) || expected.isEmpty() || !expected.equals(req.getParameter("csrfToken"))) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        try {
            String rawId = req.getParameter("id");
            if (save) {
                String name = req.getParameter("name");
                req.setAttribute("submittedName", name);
                Long id = rawId == null || rawId.isEmpty() ? null : parseId(rawId);
                req.setAttribute("selectedId", id);
                categories.save(id, name);
            } else {
                categories.delete(parseId(rawId));
            }
        } catch (IllegalArgumentException ex) {
            req.setAttribute("error", ex.getMessage());
            showPage(req, res);
            return;
        } catch (SQLException ex) {
            throw new ServletException("Không thể cập nhật chuyên mục.", ex);
        }
        res.sendRedirect(req.getContextPath() + "/admin/categories");
    }

    private static long parseId(String text) {
        try {
            long id = Long.parseLong(text);
            if (id > 0) return id;
        } catch (NumberFormatException ignored) {
            // Missing, non-numeric or outside the BIGINT range.
        }
        throw new IllegalArgumentException("Mã chuyên mục không hợp lệ.");
    }

    private void showPage(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        try {
            req.setAttribute("categories", categories.findAll());
        } catch (SQLException ex) {
            throw new ServletException("Không thể tải danh sách chuyên mục.", ex);
        }
        HttpSession session = req.getSession(false);
        synchronized (session) {
            if (session.getAttribute("csrfToken") == null) {
                session.setAttribute("csrfToken", UUID.randomUUID().toString());
            }
        }
        req.getRequestDispatcher("/WEB-INF/views/admin/categories.jsp").forward(req, res);
    }
}
