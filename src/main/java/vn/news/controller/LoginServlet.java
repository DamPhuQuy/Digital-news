package vn.news.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import vn.news.model.bean.User;
import vn.news.model.bo.AuthBO;
import vn.news.model.bo.CategoryBO;
import vn.news.util.CsrfToken;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private final AuthBO auth = new AuthBO();
    private final CategoryBO categories = new CategoryBO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("currentUser") instanceof User user) {
            res.setHeader("Cache-Control", "no-store");
            redirectToWorkspace(req, res, user);
            return;
        }
        CsrfToken.ensure(req.getSession());
        showForm(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        res.setHeader("Cache-Control", "no-store");
        if (!CsrfToken.isValid(req)) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String email = req.getParameter("email");
        User user;
        try {
            user = auth.authenticate(email, req.getParameter("password"));
        } catch (SQLException ex) {
            throw new ServletException("Không thể xác thực tài khoản.", ex);
        }
        if (user == null) {
            req.setAttribute("submittedEmail", email);
            req.setAttribute("error", "Email hoặc mật khẩu không đúng.");
            showForm(req, res);
            return;
        }

        HttpSession session = req.getSession();
        req.changeSessionId();
        CsrfToken.rotate(session);
        session.setAttribute("currentUser", user);
        redirectToWorkspace(req, res, user);
    }

    private void showForm(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        res.setHeader("Cache-Control", "no-store");
        try {
            req.setAttribute("categories", categories.findAll());
        } catch (SQLException ex) {
            throw new ServletException("Không thể tải chuyên mục.", ex);
        }
        req.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(req, res);
    }

    private void redirectToWorkspace(HttpServletRequest req, HttpServletResponse res, User user) throws IOException {
        String path = User.ADMIN.equals(user.getRole()) ? "/admin/reviews" : "/reporter/articles";
        res.sendRedirect(req.getContextPath() + path);
    }
}
