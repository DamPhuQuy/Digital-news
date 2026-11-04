package com.flashcard.dao;

import com.flashcard.model.Deck;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * DeckDAO - Lớp thao tác dữ liệu bảng decks (Bộ thẻ học).
 */
public class DeckDAO {

    /**
     * Lấy danh sách bộ thẻ kèm theo tên danh mục, tên tác giả và tiến độ học nếu có userId.
     *
     * @param categoryId ID danh mục lọc (nếu null thì lấy tất cả)
     * @param keyword    Từ khóa tìm kiếm theo tiêu đề hoặc mô tả
     * @param userId     ID học viên đang đăng nhập (để tính tiến độ % cá nhân)
     */
    public List<Deck> findAll(Integer categoryId, String keyword, Integer userId) {
        List<Deck> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT d.*, c.name AS category_name, u.full_name AS author_name " +
            "FROM decks d " +
            "JOIN categories c ON d.category_id = c.id " +
            "JOIN users u ON d.user_id = u.id " +
            "WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();

        if (categoryId != null && categoryId > 0) {
            sql.append("AND d.category_id = ? ");
            params.add(categoryId);
        }

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (LOWER(d.title) LIKE ? OR LOWER(d.description) LIKE ?) ");
            String searchPattern = "%" + keyword.trim().toLowerCase() + "%";
            params.add(searchPattern);
            params.add(searchPattern);
        }

        sql.append("ORDER BY d.id ASC");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql.toString());
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            rs = ps.executeQuery();

            while (rs.next()) {
                Deck deck = mapResultSetToDeck(rs);

                // Nếu có đăng nhập thì tải tiến độ cá nhân của bộ thẻ này
                if (userId != null && userId > 0) {
                    loadUserDeckProgress(conn, deck, userId);
                }

                list.add(deck);
            }
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi findAll: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return list;
    }

    /**
     * Lấy chi tiết một bộ thẻ theo ID.
     */
    public Deck findById(int id, Integer userId) {
        String sql = "SELECT d.*, c.name AS category_name, u.full_name AS author_name " +
                     "FROM decks d " +
                     "JOIN categories c ON d.category_id = c.id " +
                     "JOIN users u ON d.user_id = u.id " +
                     "WHERE d.id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                Deck deck = mapResultSetToDeck(rs);
                if (userId != null && userId > 0) {
                    loadUserDeckProgress(conn, deck, userId);
                }
                return deck;
            }
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi findById: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * Tạo một bộ thẻ mới.
     */
    public boolean create(Deck deck) {
        String sql = "INSERT INTO decks (category_id, user_id, title, description, level, is_public, card_count) " +
                     "VALUES (?, ?, ?, ?, ?, ?, 0)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, deck.getCategoryId());
            ps.setInt(2, deck.getUserId());
            ps.setString(3, deck.getTitle());
            ps.setString(4, deck.getDescription());
            ps.setString(5, deck.getLevel() != null ? deck.getLevel() : "Intermediate");
            ps.setBoolean(6, deck.isPublic());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet gk = ps.getGeneratedKeys();
                if (gk.next()) {
                    deck.setId(gk.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi create: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Cập nhật thông tin bộ thẻ.
     */
    public boolean update(Deck deck) {
        String sql = "UPDATE decks SET category_id = ?, title = ?, description = ?, level = ?, is_public = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, deck.getCategoryId());
            ps.setString(2, deck.getTitle());
            ps.setString(3, deck.getDescription());
            ps.setString(4, deck.getLevel());
            ps.setBoolean(5, deck.isPublic());
            ps.setInt(6, deck.getId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi update: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Xóa một bộ thẻ (Cascading xóa flashcards, progress, quiz).
     */
    public boolean delete(int id) {
        String sql = "DELETE FROM decks WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi delete: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Cập nhật lại số lượng thẻ trong bộ thẻ sau khi thêm/xóa thẻ.
     */
    public void updateCardCount(int deckId) {
        String sql = "UPDATE decks SET card_count = (SELECT COUNT(*) FROM flashcards WHERE deck_id = ?) WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, deckId);
            ps.setInt(2, deckId);
            ps.executeUpdate();
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi updateCardCount: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
    }

    /**
     * Đếm tổng số bộ thẻ.
     */
    public int countDecks() {
        String sql = "SELECT COUNT(*) FROM decks";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[DeckDAO] Lỗi countDecks: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return 0;
    }

    private void loadUserDeckProgress(Connection conn, Deck deck, int userId) {
        String progressSql = "SELECT " +
            "SUM(CASE WHEN status = 'MASTERED' THEN 1 ELSE 0 END) AS mastered_cnt, " +
            "SUM(CASE WHEN status = 'LEARNING' THEN 1 ELSE 0 END) AS learning_cnt " +
            "FROM study_progress WHERE user_id = ? AND deck_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(progressSql)) {
            ps.setInt(1, userId);
            ps.setInt(2, deck.getId());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    deck.setMasteredCount(rs.getInt("mastered_cnt"));
                    deck.setLearningCount(rs.getInt("learning_cnt"));
                }
            }
        } catch (SQLException e) {
            // Không ngắt luồng chính nếu truy vấn phụ gặp lỗi
        }
    }

    private Deck mapResultSetToDeck(ResultSet rs) throws SQLException {
        Deck deck = new Deck();
        deck.setId(rs.getInt("id"));
        deck.setCategoryId(rs.getInt("category_id"));
        deck.setUserId(rs.getInt("user_id"));
        deck.setTitle(rs.getString("title"));
        deck.setDescription(rs.getString("description"));
        deck.setLevel(rs.getString("level"));
        deck.setPublic(rs.getBoolean("is_public"));
        deck.setCardCount(rs.getInt("card_count"));
        deck.setCreatedAt(rs.getTimestamp("created_at"));
        deck.setUpdatedAt(rs.getTimestamp("updated_at"));

        deck.setCategoryName(rs.getString("category_name"));
        deck.setAuthorName(rs.getString("author_name"));
        return deck;
    }
}
