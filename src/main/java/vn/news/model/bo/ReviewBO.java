package vn.news.model.bo;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import vn.news.model.bean.ArticleStatus;
import vn.news.model.bean.ReviewArticle;
import vn.news.model.bean.ReviewEvent;
import vn.news.model.bean.User;
import vn.news.model.dao.ReviewDAO;
import vn.news.util.DBConnection;

public class ReviewBO {
    public static final String PENDING = "PENDING";
    public static final String PUBLISHED = "PUBLISHED";

    private final ReviewDAO reviews = new ReviewDAO();

    public List<ReviewArticle> findByStatus(String status) throws SQLException {
        if (!PENDING.equals(status) && !PUBLISHED.equals(status) && !ArticleStatus.REJECTED.name().equals(status)) {
            throw new IllegalArgumentException("Trạng thái danh sách không hợp lệ.");
        }
        return reviews.findByStatus(status);
    }

    public ReviewArticle findPreview(long id) throws SQLException {
        return reviews.findPreview(id);
    }

    public boolean publish(long id, User actor) throws SQLException {
        requireAdmin(actor);
        return transition(db -> reviews.publish(db, id, actor.getId()));
    }

    public boolean reject(long id, String reason, User actor) throws SQLException {
        requireAdmin(actor);
        String value = validateReason(reason);
        return transition(db -> reviews.returnToReporter(db, id, actor.getId(), value, ArticleStatus.PENDING));
    }

    public boolean unpublish(long id, String reason, User actor) throws SQLException {
        requireAdmin(actor);
        String value = validateReason(reason);
        return transition(db -> reviews.returnToReporter(db, id, actor.getId(), value, ArticleStatus.PUBLISHED));
    }

    public List<ReviewEvent> history(long articleId, User viewer) throws SQLException {
        return reviews.history(articleId, viewer);
    }

    private static void requireAdmin(User actor) {
        if (actor == null || !User.ADMIN.equals(actor.getRole())) {
            throw new SecurityException("Chỉ quản trị viên mới được duyệt bài.");
        }
    }

    private boolean transition(Transition transition) throws SQLException {
        try (Connection db = DBConnection.getConnection()) {
            db.setAutoCommit(false);
            try {
                boolean changed = transition.run(db);
                if (changed) db.commit();
                else db.rollback();
                return changed;
            } catch (SQLException | RuntimeException ex) {
                try {
                    db.rollback();
                } catch (SQLException rollback) {
                    ex.addSuppressed(rollback);
                }
                throw ex;
            }
        }
    }

    @FunctionalInterface
    private interface Transition {
        boolean run(Connection db) throws SQLException;
    }

    private String validateReason(String reason) {
        String value = reason == null ? "" : reason.strip();
        if (value.isEmpty()) {
            throw new IllegalArgumentException("Nhập lý do để phóng viên có thể chỉnh sửa bài.");
        }
        if (value.codePointCount(0, value.length()) > 500) {
            throw new IllegalArgumentException("Lý do tối đa 500 ký tự.");
        }
        return value;
    }
}
