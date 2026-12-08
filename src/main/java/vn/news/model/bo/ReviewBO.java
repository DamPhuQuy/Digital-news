package vn.news.model.bo;

import java.sql.SQLException;
import java.util.List;
import vn.news.model.bean.ReviewArticle;
import vn.news.model.dao.ReviewDAO;

public class ReviewBO {
    public static final String PENDING = "PENDING";
    public static final String PUBLISHED = "PUBLISHED";

    private final ReviewDAO reviews = new ReviewDAO();

    public List<ReviewArticle> findByStatus(String status) throws SQLException {
        if (!PENDING.equals(status) && !PUBLISHED.equals(status)) {
            throw new IllegalArgumentException("Trạng thái danh sách không hợp lệ.");
        }
        return reviews.findByStatus(status);
    }

    public ReviewArticle findPreview(long id) throws SQLException {
        return reviews.findPreview(id);
    }

    public boolean publish(long id) throws SQLException {
        return reviews.publish(id);
    }

    public boolean reject(long id, String reason) throws SQLException {
        return reviews.returnToReporter(id, validateReason(reason), PENDING);
    }

    public boolean unpublish(long id, String reason) throws SQLException {
        return reviews.returnToReporter(id, validateReason(reason), PUBLISHED);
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
