package com.flashcard.dao;

import com.flashcard.model.Flashcard;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

/**
 * FlashcardDAO - Lớp thao tác dữ liệu bảng flashcards (Thẻ từ vựng tiếng Anh).
 */
public class FlashcardDAO {

    private final DeckDAO deckDAO = new DeckDAO();

    /**
     * Lấy toàn bộ danh sách thẻ thuộc một bộ thẻ (kèm trạng thái học tập của user nếu có).
     */
    public List<Flashcard> findByDeckId(int deckId, Integer userId) {
        List<Flashcard> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder();

        if (userId != null && userId > 0) {
            sql.append(
                "SELECT f.*, sp.status AS user_status, sp.rating AS user_rating " +
                "FROM flashcards f " +
                "LEFT JOIN study_progress sp ON f.id = sp.card_id AND sp.user_id = ? " +
                "WHERE f.deck_id = ? " +
                "ORDER BY f.id ASC"
            );
        } else {
            sql.append(
                "SELECT f.*, 'NEW' AS user_status, 0 AS user_rating " +
                "FROM flashcards f " +
                "WHERE f.deck_id = ? " +
                "ORDER BY f.id ASC"
            );
        }

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql.toString());
            if (userId != null && userId > 0) {
                ps.setInt(1, userId);
                ps.setInt(2, deckId);
            } else {
                ps.setInt(1, deckId);
            }
            rs = ps.executeQuery();

            while (rs.next()) {
                Flashcard card = mapResultSetToFlashcard(rs);
                card.setUserStatus(rs.getString("user_status"));
                card.setUserRating(rs.getInt("user_rating"));
                list.add(card);
            }
        } catch (SQLException e) {
            System.err.println("[FlashcardDAO] Lỗi findByDeckId: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return list;
    }

    /**
     * Tìm thẻ theo ID.
     */
    public Flashcard findById(int id) {
        String sql = "SELECT * FROM flashcards WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                return mapResultSetToFlashcard(rs);
            }
        } catch (SQLException e) {
            System.err.println("[FlashcardDAO] Lỗi findById: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return null;
    }

    /**
     * Thêm thẻ từ vựng mới vào bộ thẻ.
     */
    public boolean create(Flashcard card) {
        String sql = "INSERT INTO flashcards (deck_id, word, phonetic, word_type, meaning, definition, example, example_meaning, synonyms, image_url) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setInt(1, card.getDeckId());
            ps.setString(2, card.getWord());
            ps.setString(3, card.getPhonetic());
            ps.setString(4, card.getWordType());
            ps.setString(5, card.getMeaning());
            ps.setString(6, card.getDefinition());
            ps.setString(7, card.getExample());
            ps.setString(8, card.getExampleMeaning());
            ps.setString(9, card.getSynonyms());
            ps.setString(10, card.getImageUrl());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                ResultSet gk = ps.getGeneratedKeys();
                if (gk.next()) {
                    card.setId(gk.getInt(1));
                }
                // Đồng bộ số lượng thẻ của Deck
                deckDAO.updateCardCount(card.getDeckId());
                return true;
            }
        } catch (SQLException e) {
            System.err.println("[FlashcardDAO] Lỗi create: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Cập nhật thông tin thẻ từ vựng.
     */
    public boolean update(Flashcard card) {
        String sql = "UPDATE flashcards SET word = ?, phonetic = ?, word_type = ?, meaning = ?, definition = ?, " +
                     "example = ?, example_meaning = ?, synonyms = ?, image_url = ? WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, card.getWord());
            ps.setString(2, card.getPhonetic());
            ps.setString(3, card.getWordType());
            ps.setString(4, card.getMeaning());
            ps.setString(5, card.getDefinition());
            ps.setString(6, card.getExample());
            ps.setString(7, card.getExampleMeaning());
            ps.setString(8, card.getSynonyms());
            ps.setString(9, card.getImageUrl());
            ps.setInt(10, card.getId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[FlashcardDAO] Lỗi update: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Xóa thẻ từ vựng.
     */
    public boolean delete(int cardId, int deckId) {
        String sql = "DELETE FROM flashcards WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, cardId);
            boolean ok = ps.executeUpdate() > 0;
            if (ok) {
                deckDAO.updateCardCount(deckId);
            }
            return ok;
        } catch (SQLException e) {
            System.err.println("[FlashcardDAO] Lỗi delete: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, null);
        }
        return false;
    }

    /**
     * Lấy các từ ngẫu nhiên trong hệ thống để tạo các đáp án gây nhiễu (Distractors) cho trắc nghiệm.
     */
    public List<String> getRandomMeanings(int excludeCardId, int limit) {
        List<String> list = new ArrayList<>();
        String sql = "SELECT meaning FROM flashcards WHERE id <> ? ORDER BY RAND() LIMIT ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, excludeCardId);
            ps.setInt(2, limit);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(rs.getString("meaning"));
            }
        } catch (SQLException e) {
            System.err.println("[FlashcardDAO] Lỗi getRandomMeanings: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return list;
    }

    /**
     * Đếm tổng số từ vựng trong hệ thống.
     */
    public int countCards() {
        String sql = "SELECT COUNT(*) FROM flashcards";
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
            System.err.println("[FlashcardDAO] Lỗi countCards: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return 0;
    }

    private Flashcard mapResultSetToFlashcard(ResultSet rs) throws SQLException {
        Flashcard card = new Flashcard();
        card.setId(rs.getInt("id"));
        card.setDeckId(rs.getInt("deck_id"));
        card.setWord(rs.getString("word"));
        card.setPhonetic(rs.getString("phonetic"));
        card.setWordType(rs.getString("word_type"));
        card.setMeaning(rs.getString("meaning"));
        card.setDefinition(rs.getString("definition"));
        card.setExample(rs.getString("example"));
        card.setExampleMeaning(rs.getString("example_meaning"));
        card.setSynonyms(rs.getString("synonyms"));
        card.setImageUrl(rs.getString("image_url"));
        card.setCreatedAt(rs.getTimestamp("created_at"));
        return card;
    }
}
