package vn.news.model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import vn.news.model.bean.ReviewArticle;
import vn.news.util.DBConnection;

public class ReviewDAO {
    private static final String LIST_COLUMNS = "a.id, a.title, a.status, u.display_name, c.name AS category_name";
    private static final String ARTICLE_JOINS = """
             FROM articles a
             JOIN users u ON u.id = a.author_id
             JOIN categories c ON c.id = a.category_id
            """;

    public List<ReviewArticle> findByStatus(String status) throws SQLException {
        String order = "PENDING".equals(status) ? "a.created_at ASC, a.id ASC" : "a.published_at DESC, a.id DESC";
        String sql = "SELECT " + LIST_COLUMNS + ARTICLE_JOINS + " WHERE a.status = ? ORDER BY " + order;
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setString(1, status);
            try (ResultSet rows = stmt.executeQuery()) {
                List<ReviewArticle> articles = new ArrayList<>();
                while (rows.next()) articles.add(readListItem(rows));
                return articles;
            }
        }
    }

    public ReviewArticle findPreview(long id) throws SQLException {
        String sql = "SELECT " + LIST_COLUMNS + ", a.summary, a.content, a.image_url, a.published_at"
                + ARTICLE_JOINS + " WHERE a.id = ? AND a.status IN ('PENDING', 'PUBLISHED')";
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setLong(1, id);
            try (ResultSet rows = stmt.executeQuery()) {
                if (!rows.next()) return null;
                ReviewArticle article = readListItem(rows);
                article.setSummary(rows.getString("summary"));
                article.setContent(rows.getString("content"));
                article.setImageUrl(rows.getString("image_url"));
                article.setPublishedAt(rows.getTimestamp("published_at"));
                return article;
            }
        }
    }

    public boolean publish(long id) throws SQLException {
        String sql = """
                UPDATE articles
                SET status = 'PUBLISHED', published_at = CURRENT_TIMESTAMP, rejection_reason = NULL
                WHERE id = ? AND status = 'PENDING'
                """;
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setLong(1, id);
            return stmt.executeUpdate() == 1;
        }
    }

    public boolean returnToReporter(long id, String reason, String expectedStatus) throws SQLException {
        String sql = """
                UPDATE articles
                SET status = 'REJECTED', rejection_reason = ?, published_at = NULL
                WHERE id = ? AND status = ?
                """;
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setString(1, reason);
            stmt.setLong(2, id);
            stmt.setString(3, expectedStatus);
            return stmt.executeUpdate() == 1;
        }
    }

    private ReviewArticle readListItem(ResultSet rows) throws SQLException {
        return new ReviewArticle(rows.getLong("id"), rows.getString("title"), rows.getString("display_name"),
                rows.getString("category_name"), rows.getString("status"));
    }
}
