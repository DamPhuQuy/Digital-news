package vn.news.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import vn.news.model.bo.CategoryBO;

@WebServlet("/admin/categories/*")
public class CategoryServlet extends HttpServlet {
    private final CategoryBO categories = new CategoryBO();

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
        req.getRequestDispatcher("/WEB-INF/views/admin/categories.jsp").forward(req, res);
    }
}
