package vn.news.model.bo;

import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Objects;
import vn.news.model.bean.Article;
import vn.news.model.bean.ArticleStatus;
import vn.news.model.dao.ReporterArticleDAO;
import vn.news.util.DBConnection;

public class ReporterArticleBO {
    private static final int MYSQL_MISSING_FOREIGN_KEY = 1452;
    private static final int MAX_CONTENT_BYTES = 65_535;
    private final ReporterArticleDAO articles = new ReporterArticleDAO();

    public List<Article> list(long authorId) throws SQLException {
        try (Connection db = DBConnection.getConnection()) {
            return articles.findByAuthor(db, authorId);
        }
    }

    public Article findEditable(long authorId, long id) throws SQLException {
        try (Connection db = DBConnection.getConnection()) {
            return requireEditable(db, authorId, id, false);
        }
    }

    public void save(long authorId, Article article) throws SQLException {
        try (Connection db = DBConnection.getConnection()) {
            db.setAutoCommit(false);
            try {
                // Even an unchanged save must serialize with a concurrent status update.
                Article current = article.getId() == 0 ? null : requireEditable(db, authorId, article.getId(), true);
                validateFields(article);
                requireCategory(db, article.getCategoryId());
                if (current == null) {
                    articles.insert(db, authorId, article, ArticleStatus.DRAFT);
                } else if (contentChanged(current, article)
                        && !articles.update(db, authorId, article, current.getStatus())) {
                    throw new StateConflictException();
                }
                db.commit();
            } catch (SQLException | RuntimeException ex) {
                rollback(db, ex);
                if (ex instanceof SQLException sqlError && sqlError.getErrorCode() == MYSQL_MISSING_FOREIGN_KEY
                        && ex.getSuppressed().length == 0) {
                    requireCategory(db, article.getCategoryId());
                }
                throw ex;
            }
        }
    }

    public void delete(long authorId, long id) throws SQLException {
        try (Connection db = DBConnection.getConnection()) {
            Article article = requireEditable(db, authorId, id, false);
            if (!articles.delete(db, authorId, id, article.getStatus())) throw new StateConflictException();
        }
    }

    public void submit(long authorId, long id) throws SQLException {
        try (Connection db = DBConnection.getConnection()) {
            db.setAutoCommit(false);
            try {
                // The content validated here cannot change before the state transition.
                Article article = requireEditable(db, authorId, id, true);
                validateFields(article);
                if (!articles.changeStatus(db, authorId, id, article.getStatus(), ArticleStatus.PENDING)) {
                    throw new StateConflictException();
                }
                db.commit();
            } catch (SQLException | RuntimeException ex) {
                rollback(db, ex);
                throw ex;
            }
        }
    }

    private static void rollback(Connection db, Exception failure) {
        try {
            db.rollback();
        } catch (SQLException ex) {
            failure.addSuppressed(ex);
        }
    }

    private Article requireEditable(Connection db, long authorId, long id, boolean lock) throws SQLException {
        Article article = articles.findOwned(db, authorId, id, lock);
        if (article == null) throw new ArticleNotFoundException();
        if (!article.getStatus().isEditable()) throw new StateConflictException();
        return article;
    }

    private void requireCategory(Connection db, long categoryId) throws SQLException {
        if (!articles.categoryExists(db, categoryId)) {
            throw new IllegalArgumentException("Chuyên mục không còn tồn tại. Vui lòng chọn lại.");
        }
    }

    static void validateFields(Article article) {
        String title = strip(article.getTitle());
        String summary = strip(article.getSummary());
        String content = strip(article.getContent());
        String imageUrl = strip(article.getImageUrl());

        if (title.isEmpty()) throw new IllegalArgumentException("Vui lòng nhập tiêu đề.");
        requireLength(title, 255, "Tiêu đề");
        if (article.getCategoryId() <= 0) throw new IllegalArgumentException("Vui lòng chọn chuyên mục.");
        requireLength(summary, 500, "Tóm tắt");
        if (content.isEmpty()) throw new IllegalArgumentException("Vui lòng nhập nội dung.");
        if (content.getBytes(StandardCharsets.UTF_8).length > MAX_CONTENT_BYTES) {
            throw new IllegalArgumentException("Nội dung vượt quá giới hạn 65.535 byte UTF-8.");
        }
        requireLength(imageUrl, 2048, "URL ảnh");
        if (!imageUrl.isEmpty()) validateImageUrl(imageUrl);

        article.setTitle(title);
        article.setSummary(summary);
        article.setContent(content);
        article.setImageUrl(imageUrl.isEmpty() ? null : imageUrl);
    }

    private static void requireLength(String value, int max, String label) {
        if (value.codePointCount(0, value.length()) > max) {
            throw new IllegalArgumentException(label + " không được dài quá " + max + " ký tự.");
        }
    }

    private static void validateImageUrl(String value) {
        try {
            URI uri = URI.create(value);
            if (("http".equalsIgnoreCase(uri.getScheme()) || "https".equalsIgnoreCase(uri.getScheme()))
                    && uri.getHost() != null && uri.getRawUserInfo() == null && uri.getPort() <= 65535) return;
        } catch (IllegalArgumentException ignored) {
            // Use the same message for malformed and unsupported URLs.
        }
        throw new IllegalArgumentException("URL ảnh phải là địa chỉ HTTP hoặc HTTPS hợp lệ.");
    }

    private static String strip(String value) {
        if (value == null) return "";
        int start = 0;
        int end = value.length();
        while (start < end && isSpace(value.codePointAt(start))) {
            start += Character.charCount(value.codePointAt(start));
        }
        while (end > start && isSpace(value.codePointBefore(end))) {
            end -= Character.charCount(value.codePointBefore(end));
        }
        return value.substring(start, end);
    }

    private static boolean isSpace(int character) {
        return Character.isWhitespace(character) || Character.isSpaceChar(character);
    }

    private static boolean contentChanged(Article current, Article updated) {
        return current.getCategoryId() != updated.getCategoryId()
                || !Objects.equals(current.getTitle(), updated.getTitle())
                || !Objects.equals(current.getSummary(), updated.getSummary())
                || !Objects.equals(current.getContent(), updated.getContent())
                || !Objects.equals(current.getImageUrl(), updated.getImageUrl());
    }

    public static class ArticleNotFoundException extends RuntimeException {
        public ArticleNotFoundException() {
            super("Không tìm thấy bài viết.");
        }
    }

    public static class StateConflictException extends RuntimeException {
        public StateConflictException() {
            super("Không thể sửa, xóa hoặc gửi duyệt bài ở trạng thái hiện tại.");
        }
    }
}
