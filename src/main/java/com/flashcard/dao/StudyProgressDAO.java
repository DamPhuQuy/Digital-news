package com.flashcard.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

/**
 * StudyProgressDAO - Lớp quản lý tiến độ ghi nhớ từ vựng của người học.
 */
public class StudyProgressDAO {

    /**
     * Cập nhật hoặc lưu mới tiến độ học của một từ vựng.
     *
     * @param userId Người học
     * @param cardId Thẻ từ vựng
     * @param deckId Bộ thẻ
     * @param status 'LEARNING' hoặc 'MASTERED'
     * @param rating Đánh giá độ khó: 1 (Chưa nhớ), 2 (Tạm ổn), 3 (Đã thuộc)
     */
    public boolean saveOrUpdateProgress(int userId, int cardId, int deckId, String status, int rating) {
        // Kiểm tra xem đã có bản ghi chưa
        String checkSql = "SELECT id, review_count FROM study_progress WHERE user_id = ? AND card_id = ?";
        String insertSql = "INSERT INTO study_progress (user_id, card_id, deck_id, status, rating, review_count) VALUES (?, ?, ?, ?, ?, 1)";
        String updateSql = "UPDATE study_progress SET status = ?, rating = ?, review_count = review_count + 1 WHERE id = ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(checkSql);
            ps.setInt(1, userId);
            ps.setInt(2, cardId);
            rs = ps.executeQuery();

            if (rs.next()) {
                int existingId = rs.getInt("id");
                ps.close();

                ps = conn.prepareStatement(updateSql);
                ps.setString(1, status);
                ps.setInt(2, rating);
                ps.setInt(3, existingId);
                return ps.executeUpdate() > 0;
            } else {
                ps.close();

                ps = conn.prepareStatement(insertSql);
                ps.setInt(1, userId);
                ps.setInt(2, cardId);
                ps.setInt(3, deckId);
                ps.setString(4, status);
                ps.setInt(5, rating);
                return ps.executeUpdate() > 0;
            }
        } catch (SQLException e) {
            System.err.println("[StudyProgressDAO] Lỗi saveOrUpdateProgress: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return false;
    }

    /**
     * Lấy các chỉ số thống kê học tập tổng quan của một người dùng.
     */
    public Map<String, Integer> getUserStats(int userId) {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("mastered", 0);
        stats.put("learning", 0);
        stats.put("totalStudied", 0);

        String sql = "SELECT " +
            "SUM(CASE WHEN status = 'MASTERED' THEN 1 ELSE 0 END) AS mastered_cnt, " +
            "SUM(CASE WHEN status = 'LEARNING' THEN 1 ELSE 0 END) AS learning_cnt, " +
            "COUNT(*) AS total_studied " +
            "FROM study_progress WHERE user_id = ?";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            rs = ps.executeQuery();

            if (rs.next()) {
                stats.put("mastered", rs.getInt("mastered_cnt"));
                stats.put("learning", rs.getInt("learning_cnt"));
                stats.put("totalStudied", rs.getInt("total_studied"));
            }
        } catch (SQLException e) {
            System.err.println("[StudyProgressDAO] Lỗi getUserStats: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return stats;
    }

    /**
     * Đặt lại tiến độ học của một bộ thẻ để người dùng có thể học lại từ đầu.
     */
    public boolean resetDeckProgress(int userId, int deckId) {
        String sql = "DELETE FROM study_progress WHERE user_id = ? AND deck_id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, userId);
            ps.setInt(2, deckId);
            return ps.executeUpdate() >= 0;
        } catch (SQLException e) {
            System.err.println("[StudyProgressDAO] Lỗi resetDeckProgress: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }
}
