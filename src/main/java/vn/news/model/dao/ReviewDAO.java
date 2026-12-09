package vn.news.model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import vn.news.model.bean.ArticleStatus;
import vn.news.model.bean.ReviewEvent;
import vn.news.model.bean.ReviewArticle;
import vn.news.model.bean.User;
import vn.news.model.bo.ReporterArticleBO.ArticleNotFoundException;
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

    public boolean publish(Connection db, long id, long actorId) throws SQLException {
        String sql = """
                UPDATE articles
                SET status = 'PUBLISHED', published_at = CURRENT_TIMESTAMP, rejection_reason = NULL
                WHERE id = ? AND status = 'PENDING'
                """;
        try (PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setLong(1, id);
            if (stmt.executeUpdate() != 1) return false;
        }
        insertEvent(db, id, actorId, ArticleStatus.PENDING, ArticleStatus.PUBLISHED, null);
        return true;
    }

    public boolean returnToReporter(Connection db, long id, long actorId, String reason, ArticleStatus expectedStatus)
            throws SQLException {
        String sql = """
                UPDATE articles
                SET status = 'REJECTED', rejection_reason = ?, published_at = NULL
                WHERE id = ? AND status = ?
                """;
        try (PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setString(1, reason);
            stmt.setLong(2, id);
            stmt.setString(3, expectedStatus.name());
            if (stmt.executeUpdate() != 1) return false;
        }
        insertEvent(db, id, actorId, expectedStatus, ArticleStatus.REJECTED, reason);
        return true;
    }

    public List<ReviewEvent> history(long articleId, User viewer) throws SQLException {
        if (viewer == null || (!User.ADMIN.equals(viewer.getRole()) && !User.REPORTER.equals(viewer.getRole()))) {
            throw new ArticleNotFoundException();
        }
        try (Connection db = DBConnection.getConnection()) {
            String sql = "SELECT e.id, u.display_name, e.from_status, e.to_status, e.occurred_at, e.reason "
                    + "FROM articles a LEFT JOIN article_review_events e ON e.article_id = a.id "
                    + "LEFT JOIN users u ON u.id = e.actor_id "
                    + "WHERE a.id = ? AND (? OR a.author_id = ?) "
                    + "ORDER BY e.occurred_at, e.id";
            try (PreparedStatement stmt = db.prepareStatement(sql)) {
                stmt.setLong(1, articleId);
                stmt.setBoolean(2, User.ADMIN.equals(viewer.getRole()));
                stmt.setLong(3, viewer.getId());
                try (ResultSet rows = stmt.executeQuery()) {
                    if (!rows.next()) throw new ArticleNotFoundException();
                    List<ReviewEvent> events = new ArrayList<>();
                    do {
                        if (rows.getObject("id") == null) continue;
                        events.add(new ReviewEvent(rows.getString("display_name"),
                                ArticleStatus.valueOf(rows.getString("from_status")),
                                ArticleStatus.valueOf(rows.getString("to_status")), rows.getTimestamp("occurred_at"),
                                rows.getString("reason")));
                    } while (rows.next());
                    return events;
                }
            }
        }
    }

    public void insertEvent(Connection db, long articleId, long actorId, ArticleStatus fromStatus,
                            ArticleStatus toStatus, String reason) throws SQLException {
        String sql = "INSERT INTO article_review_events (article_id, actor_id, from_status, to_status, reason) "
                + "VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setLong(1, articleId);
            stmt.setLong(2, actorId);
            stmt.setString(3, fromStatus.name());
            stmt.setString(4, toStatus.name());
            stmt.setString(5, reason);
            stmt.executeUpdate();
        }
    }

    private ReviewArticle readListItem(ResultSet rows) throws SQLException {
        return new ReviewArticle(rows.getLong("id"), rows.getString("title"), rows.getString("display_name"),
                rows.getString("category_name"), rows.getString("status"));
    }
}
