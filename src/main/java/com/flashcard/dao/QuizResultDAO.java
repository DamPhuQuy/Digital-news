package com.flashcard.dao;

import com.flashcard.model.QuizResult;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * QuizResultDAO - Quản lý và lưu trữ kết quả các bài kiểm tra trắc nghiệm.
 */
public class QuizResultDAO {

    /**
     * Lưu kết quả bài làm trắc nghiệm của học viên.
     */
    public boolean saveResult(QuizResult result) {
        String sql = "INSERT INTO quiz_results (user_id, deck_id, score, total_questions, time_taken_seconds) VALUES (?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, result.getUserId());
            ps.setInt(2, result.getDeckId());
            ps.setInt(3, result.getScore());
            ps.setInt(4, result.getTotalQuestions());
            ps.setInt(5, result.getTimeTakenSeconds());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet gk = ps.getGeneratedKeys();
                if (gk.next()) {
                    result.setId(gk.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[QuizResultDAO] Lỗi saveResult: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Lấy lịch sử làm bài gần đây của người dùng.
     */
    public List<QuizResult> findRecentByUserId(int userId, int limit) {
        List<QuizResult> list = new ArrayList<>();
        String sql = "SELECT qr.*, d.title AS deck_title " +
                     "FROM quiz_results qr " +
                     "JOIN decks d ON qr.deck_id = d.id " +
                     "WHERE qr.user_id = ? " +
                     "ORDER BY qr.created_at DESC LIMIT ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, limit);
            rs = ps.executeQuery();

            while (rs.next()) {
                QuizResult qr = new QuizResult();
                qr.setId(rs.getInt("id"));
                qr.setUserId(rs.getInt("user_id"));
                qr.setDeckId(rs.getInt("deck_id"));
                qr.setScore(rs.getInt("score"));
                qr.setTotalQuestions(rs.getInt("total_questions"));
                qr.setTimeTakenSeconds(rs.getInt("time_taken_seconds"));
                qr.setCreatedAt(rs.getTimestamp("created_at"));
                qr.setDeckTitle(rs.getString("deck_title"));
                list.add(qr);
            }
        } catch (SQLException e) {
            System.err.println("[QuizResultDAO] Lỗi findRecentByUserId: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return list;
    }
}
