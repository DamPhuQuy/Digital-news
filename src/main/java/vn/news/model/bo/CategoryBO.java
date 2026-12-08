package vn.news.model.bo;

import java.sql.SQLException;
import java.util.List;
import vn.news.model.bean.Category;
import vn.news.model.dao.CategoryDAO;

public class CategoryBO {
    private static final int MYSQL_DUPLICATE_ENTRY = 1062;
    private static final int MYSQL_ROW_IS_REFERENCED = 1451;
    private final CategoryDAO categories = new CategoryDAO();

    public List<Category> findAll() throws SQLException {
        return categories.findAll();
    }

    public void save(Long id, String input) throws SQLException {
        String name = input == null ? "" : input.strip();
        if (name.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng nhập tên chuyên mục.");
        }
        if (name.codePointCount(0, name.length()) > 100) {
            throw new IllegalArgumentException("Tên chuyên mục không được dài quá 100 ký tự.");
        }
        try {
            if (id == null) {
                categories.insert(name);
            } else if (!categories.rename(id, name)) {
                throw new IllegalArgumentException("Chuyên mục không còn tồn tại.");
            }
        } catch (SQLException ex) {
            if (ex.getErrorCode() == MYSQL_DUPLICATE_ENTRY) {
                throw new IllegalArgumentException("Tên chuyên mục đã tồn tại.", ex);
            }
            throw ex;
        }
    }

    public void delete(long id) throws SQLException {
        try {
            if (!categories.delete(id)) {
                throw new IllegalArgumentException("Chuyên mục không còn tồn tại.");
            }
        } catch (SQLException ex) {
            if (ex.getErrorCode() == MYSQL_ROW_IS_REFERENCED) {
                throw new IllegalArgumentException("Không thể xóa chuyên mục còn bài viết.", ex);
            }
            throw ex;
        }
    }
}
