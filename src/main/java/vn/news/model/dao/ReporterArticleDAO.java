package vn.news.model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import vn.news.model.bean.Article;
import vn.news.model.bean.ArticleStatus;

public class ReporterArticleDAO {
    private static final String COLUMNS = "a.id, a.author_id, a.category_id, a.title, a.summary, a.image_url, "
            + "a.status, a.rejection_reason, a.created_at, a.published_at";
    private static final String OWNED_IN_STATE = " WHERE id = ? AND author_id = ? AND status = ?";

    public List<Article> findByAuthor(Connection db, long authorId) throws SQLException {
        String sql = "SELECT " + COLUMNS + ", c.name AS category_name FROM articles a "
                + "JOIN categories c ON c.id = a.category_id WHERE a.author_id = ? "
                + "ORDER BY a.created_at DESC, a.id DESC";
        try (PreparedStatement statement = db.prepareStatement(sql)) {
            statement.setLong(1, authorId);
            try (ResultSet rows = statement.executeQuery()) {
                List<Article> articles = new ArrayList<>();
                while (rows.next()) {
                    Article article = readArticle(rows);
                    article.setCategoryName(rows.getString("category_name"));
                    articles.add(article);
                }
                return articles;
            }
        }
    }

    public Article findOwned(Connection db, long authorId, long id, boolean lock) throws SQLException {
        String sql = "SELECT " + COLUMNS + ", a.content FROM articles a WHERE a.id = ? AND a.author_id = ?";
        if (lock) sql += " FOR UPDATE";
        try (PreparedStatement statement = db.prepareStatement(sql)) {
            statement.setLong(1, id);
            statement.setLong(2, authorId);
            try (ResultSet rows = statement.executeQuery()) {
                if (!rows.next()) return null;
                Article article = readArticle(rows);
                article.setContent(rows.getString("content"));
                return article;
            }
        }
    }

    public boolean categoryExists(Connection db, long id) throws SQLException {
        try (PreparedStatement statement = db.prepareStatement("SELECT id FROM categories WHERE id = ?")) {
            statement.setLong(1, id);
            try (ResultSet rows = statement.executeQuery()) {
                return rows.next();
            }
        }
    }

    public void insert(Connection db, long authorId, Article article, ArticleStatus status) throws SQLException {
        String sql = "INSERT INTO articles (category_id, title, summary, content, image_url, author_id, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement statement = db.prepareStatement(sql)) {
            bindContent(statement, article);
            statement.setLong(6, authorId);
            statement.setString(7, status.name());
            statement.executeUpdate();
        }
    }

    public boolean update(Connection db, long authorId, Article article, ArticleStatus expected) throws SQLException {
        String sql = "UPDATE articles SET category_id = ?, title = ?, summary = ?, content = ?, image_url = ?"
                + OWNED_IN_STATE;
        try (PreparedStatement statement = db.prepareStatement(sql)) {
            bindContent(statement, article);
            bindOwnedInState(statement, 6, authorId, article.getId(), expected);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean delete(Connection db, long authorId, long id, ArticleStatus expected) throws SQLException {
        try (PreparedStatement statement = db.prepareStatement("DELETE FROM articles" + OWNED_IN_STATE)) {
            bindOwnedInState(statement, 1, authorId, id, expected);
            return statement.executeUpdate() == 1;
        }
    }

    public boolean changeStatus(Connection db, long authorId, long id, ArticleStatus expected, ArticleStatus next)
            throws SQLException {
        String sql = "UPDATE articles SET status = ?, rejection_reason = NULL, published_at = NULL" + OWNED_IN_STATE;
        try (PreparedStatement statement = db.prepareStatement(sql)) {
            statement.setString(1, next.name());
            bindOwnedInState(statement, 2, authorId, id, expected);
            return statement.executeUpdate() == 1;
        }
    }

    private static void bindContent(PreparedStatement statement, Article article) throws SQLException {
        statement.setLong(1, article.getCategoryId());
        statement.setString(2, article.getTitle());
        statement.setString(3, article.getSummary());
        statement.setString(4, article.getContent());
        statement.setString(5, article.getImageUrl());
    }

    private static void bindOwnedInState(PreparedStatement statement, int start, long authorId, long id,
                                         ArticleStatus status) throws SQLException {
        statement.setLong(start, id);
        statement.setLong(start + 1, authorId);
        statement.setString(start + 2, status.name());
    }

    private static Article readArticle(ResultSet rows) throws SQLException {
        Article article = new Article();
        article.setId(rows.getLong("id"));
        article.setAuthorId(rows.getLong("author_id"));
        article.setCategoryId(rows.getLong("category_id"));
        article.setTitle(rows.getString("title"));
        article.setSummary(rows.getString("summary"));
        article.setImageUrl(rows.getString("image_url"));
        article.setStatus(ArticleStatus.valueOf(rows.getString("status")));
        article.setRejectionReason(rows.getString("rejection_reason"));
        article.setCreatedAt(rows.getObject("created_at", LocalDateTime.class));
        article.setPublishedAt(rows.getObject("published_at", LocalDateTime.class));
        return article;
    }
}
