package vn.news.model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import vn.news.model.bean.PublishedArticle;
import vn.news.util.DBConnection;

public class PublicArticleDAO {
    private static final String CARD_COLUMNS = "a.id, a.title, a.summary, a.image_url, a.published_at";
    private static final String PUBLISHED = " WHERE a.status = 'PUBLISHED'";

    private String filters(String q, Long categoryId) {
        return PUBLISHED + (q.isEmpty() ? "" : " AND LOCATE(?, a.title) > 0")
                + (categoryId == null ? "" : " AND a.category_id = ?");
    }

    private int bindFilters(PreparedStatement stmt, String q, Long categoryId) throws SQLException {
        int i = 1;
        if (!q.isEmpty()) stmt.setString(i++, q);
        if (categoryId != null) stmt.setLong(i++, categoryId);
        return i;
    }

    public long countPublished(String q, Long categoryId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM articles a" + filters(q, categoryId);
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            bindFilters(stmt, q, categoryId);
            try (ResultSet rows = stmt.executeQuery()) {
                rows.next();
                return rows.getLong(1);
            }
        }
    }

    public List<PublishedArticle> findPublished(String q, Long categoryId, int limit, long offset) throws SQLException {
        String sql = "SELECT " + CARD_COLUMNS + " FROM articles a" + filters(q, categoryId)
                + " ORDER BY a.published_at DESC, a.id DESC LIMIT ? OFFSET ?";
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            int i = bindFilters(stmt, q, categoryId);
            stmt.setInt(i++, limit);
            stmt.setLong(i, offset);
            try (ResultSet rows = stmt.executeQuery()) {
                List<PublishedArticle> articles = new ArrayList<>(limit);
                while (rows.next()) articles.add(readCard(rows));
                return articles;
            }
        }
    }

    public PublishedArticle findPublishedById(long id) throws SQLException {
        String sql = "SELECT " + CARD_COLUMNS + ", a.content, u.display_name, c.name AS category_name"
                + " FROM articles a JOIN users u ON u.id = a.author_id JOIN categories c ON c.id = a.category_id"
                + PUBLISHED + " AND a.id = ?";
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setLong(1, id);
            try (ResultSet rows = stmt.executeQuery()) {
                if (!rows.next()) return null;
                PublishedArticle article = readCard(rows);
                article.setContent(rows.getString("content"));
                article.setAuthorName(rows.getString("display_name"));
                article.setCategoryName(rows.getString("category_name"));
                return article;
            }
        }
    }

    private PublishedArticle readCard(ResultSet rows) throws SQLException {
        PublishedArticle article = new PublishedArticle();
        article.setId(rows.getLong("id"));
        article.setTitle(rows.getString("title"));
        article.setSummary(rows.getString("summary"));
        article.setImageUrl(rows.getString("image_url"));
        article.setPublishedAt(rows.getTimestamp("published_at"));
        return article;
    }
}
