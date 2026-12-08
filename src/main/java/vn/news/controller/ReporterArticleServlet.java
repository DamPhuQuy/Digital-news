package vn.news.controller;

import jakarta.el.ELException;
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
import vn.news.model.bean.Article;
import vn.news.model.bo.CategoryBO;
import vn.news.model.bo.ReporterArticleBO;
import vn.news.model.bo.ReporterArticleBO.ArticleNotFoundException;
import vn.news.model.bo.ReporterArticleBO.StateConflictException;

@WebServlet({"/reporter/articles", "/reporter/form", "/reporter/save", "/reporter/delete", "/reporter/submit"})
public class ReporterArticleServlet extends HttpServlet {
    private static final String LIST = "/reporter/articles";
    private static final String FORM = "/reporter/form";
    private static final String SAVE = "/reporter/save";
    private static final String DELETE = "/reporter/delete";
    private static final String SUBMIT = "/reporter/submit";
    private static final String REPORTER_ID = "reporterId";
    private static final String CSRF_TOKEN = "csrfToken";
    private static final String NOTICE = "reporterNotice";
    private static final int INVALID_ARTICLE = 422;

    private final ReporterArticleBO articles = new ReporterArticleBO();
    private final CategoryBO categories = new CategoryBO();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        res.setHeader("Cache-Control", "no-store");
        HttpSession session = req.getSession(false);
        Object user = session == null ? null : session.getAttribute("currentUser");
        if (user == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        Long authorId = reporterId(user);
        if (authorId == null) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        req.setAttribute(REPORTER_ID, authorId);
        super.service(req, res);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        try {
            switch (req.getServletPath()) {
                case LIST -> showList(req, res);
                case FORM -> {
                    String rawId = req.getParameter("id");
                    Article article = rawId == null ? new Article()
                            : articles.findEditable(authorId(req), parseId(rawId));
                    showForm(req, res, article);
                }
                default -> methodNotAllowed(res, "POST");
            }
        } catch (IllegalArgumentException ex) {
            res.sendError(HttpServletResponse.SC_BAD_REQUEST, ex.getMessage());
        } catch (ArticleNotFoundException ex) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND, ex.getMessage());
        } catch (StateConflictException ex) {
            showListError(req, res, HttpServletResponse.SC_CONFLICT, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Không thể tải dữ liệu bài viết.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String path = req.getServletPath();
        if (LIST.equals(path) || FORM.equals(path)) {
            methodNotAllowed(res, "GET, HEAD");
            return;
        }
        if (!validCsrf(req)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Phiên làm việc đã thay đổi. Vui lòng tải lại trang.");
            return;
        }

        long id;
        String rawId = req.getParameter("id");
        try {
            id = SAVE.equals(path) && (rawId == null || rawId.isEmpty()) ? 0 : parseId(rawId);
        } catch (IllegalArgumentException ex) {
            res.sendError(HttpServletResponse.SC_BAD_REQUEST, ex.getMessage());
            return;
        }

        Article submitted = SAVE.equals(path) ? readForm(req, id) : null;
        try {
            long authorId = authorId(req);
            String notice;
            switch (path) {
                case SAVE -> {
                    articles.save(authorId, submitted);
                    notice = id == 0 ? "Đã tạo bản nháp." : "Đã lưu thay đổi.";
                }
                case DELETE -> {
                    articles.delete(authorId, id);
                    notice = "Đã xóa bài viết.";
                }
                case SUBMIT -> {
                    articles.submit(authorId, id);
                    notice = "Đã gửi bài để duyệt.";
                }
                default -> {
                    res.sendError(HttpServletResponse.SC_NOT_FOUND);
                    return;
                }
            }
            HttpSession session = req.getSession(false);
            if (session != null) session.setAttribute(NOTICE, notice);
            res.setStatus(HttpServletResponse.SC_SEE_OTHER);
            res.setHeader("Location", res.encodeRedirectURL(req.getContextPath() + LIST));
        } catch (IllegalArgumentException ex) {
            if (submitted == null) {
                showListError(req, res, INVALID_ARTICLE, "Chưa thể gửi bài. " + ex.getMessage());
            } else {
                res.setStatus(INVALID_ARTICLE);
                req.setAttribute("error", ex.getMessage());
                try {
                    showForm(req, res, submitted);
                } catch (SQLException sqlError) {
                    throw new ServletException("Không thể tải chuyên mục.", sqlError);
                }
            }
        } catch (ArticleNotFoundException ex) {
            res.sendError(HttpServletResponse.SC_NOT_FOUND, ex.getMessage());
        } catch (StateConflictException ex) {
            showListError(req, res, HttpServletResponse.SC_CONFLICT, ex.getMessage());
        } catch (SQLException ex) {
            throw new ServletException("Không thể cập nhật bài viết.", ex);
        }
    }

    private static Long reporterId(Object user) {
        try {
            ELProcessor el = new ELProcessor();
            el.defineBean("user", user);
            if (!"REPORTER".equals(el.getValue("user.role", String.class))) return null;
            Long id = el.getValue("user.id", Long.class);
            return id != null && id > 0 ? id : null;
        } catch (ELException ex) {
            return null;
        }
    }

    private static long authorId(HttpServletRequest req) {
        return (Long) req.getAttribute(REPORTER_ID);
    }

    private static long parseId(String value) {
        try {
            long id = Long.parseLong(value);
            if (id > 0) return id;
        } catch (NumberFormatException ignored) {
            // Missing, non-numeric or outside the BIGINT range.
        }
        throw new IllegalArgumentException("Mã bài viết không hợp lệ.");
    }

    private static Article readForm(HttpServletRequest req, long id) {
        Article article = new Article();
        article.setId(id);
        try {
            article.setCategoryId(Long.parseLong(req.getParameter("categoryId")));
        } catch (NumberFormatException ignored) {
            // The BO reports a missing or invalid category with the other form errors.
        }
        article.setTitle(req.getParameter("title"));
        article.setSummary(req.getParameter("summary"));
        article.setContent(req.getParameter("content"));
        article.setImageUrl(req.getParameter("imageUrl"));
        return article;
    }

    private static boolean validCsrf(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        Object token = session == null ? null : session.getAttribute(CSRF_TOKEN);
        return token instanceof String expected && !expected.isEmpty() && expected.equals(req.getParameter(CSRF_TOKEN));
    }

    private void showList(HttpServletRequest req, HttpServletResponse res)
            throws SQLException, ServletException, IOException {
        req.setAttribute("articles", articles.list(authorId(req)));
        HttpSession session = req.getSession(false);
        if (session != null) {
            synchronized (session) {
                if (req.getAttribute("error") == null) {
                    req.setAttribute("notice", session.getAttribute(NOTICE));
                }
                session.removeAttribute(NOTICE);
            }
        }
        showPage(req, res, "list");
    }

    private void showListError(HttpServletRequest req, HttpServletResponse res, int status, String message)
            throws ServletException, IOException {
        res.setStatus(status);
        req.setAttribute("error", message);
        try {
            showList(req, res);
        } catch (SQLException ex) {
            throw new ServletException("Không thể tải danh sách bài viết.", ex);
        }
    }

    private void showForm(HttpServletRequest req, HttpServletResponse res, Article article)
            throws SQLException, ServletException, IOException {
        req.setAttribute("article", article);
        showPage(req, res, "form");
    }

    private void showPage(HttpServletRequest req, HttpServletResponse res, String view)
            throws SQLException, ServletException, IOException {
        req.setAttribute("categories", categories.findAll());
        HttpSession session = req.getSession(false);
        if (session != null) {
            synchronized (session) {
                if (session.getAttribute(CSRF_TOKEN) == null) {
                    session.setAttribute(CSRF_TOKEN, UUID.randomUUID().toString());
                }
            }
        }
        req.getRequestDispatcher("/WEB-INF/views/reporter/" + view + ".jsp").forward(req, res);
    }

    private static void methodNotAllowed(HttpServletResponse res, String allowed) throws IOException {
        res.setHeader("Allow", allowed);
        res.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
    }
}
