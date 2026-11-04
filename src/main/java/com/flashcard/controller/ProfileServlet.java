package com.flashcard.controller;

import com.flashcard.dao.QuizResultDAO;
import com.flashcard.dao.StudyProgressDAO;
import com.flashcard.dao.UserDAO;
import com.flashcard.model.QuizResult;
import com.flashcard.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * Controller quản lý trang hồ sơ cá nhân và theo dõi kết quả học tập của học viên.
 */
@WebServlet(name = "ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();
    private final StudyProgressDAO progressDAO = new StudyProgressDAO();
    private final QuizResultDAO quizResultDAO = new QuizResultDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        // Lấy thông tin mới nhất từ CSDL
        User user = userDAO.findById(currentUser.getId());
        Map<String, Integer> stats = progressDAO.getUserStats(user.getId());
        List<QuizResult> recentQuizzes = quizResultDAO.findRecentByUserId(user.getId(), 5);

        req.setAttribute("user", user);
        req.setAttribute("stats", stats);
        req.setAttribute("recentQuizzes", recentQuizzes);

        req.getRequestDispatcher("/WEB-INF/views/profile/profile.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String fullName = req.getParameter("fullName");
        String email = req.getParameter("email");

        if (fullName == null || fullName.trim().isEmpty() || email == null || email.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/profile?error=empty_fields");
            return;
        }

        currentUser.setFullName(fullName.trim());
        currentUser.setEmail(email.trim());

        boolean updated = userDAO.updateProfile(currentUser);
        if (updated) {
            session.setAttribute("currentUser", currentUser);
            resp.sendRedirect(req.getContextPath() + "/profile?message=updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/profile?error=update_failed");
        }
    }
}
