package vn.news.model.bo;

import java.sql.SQLException;
import java.util.List;
import vn.news.model.bean.PublishedArticle;
import vn.news.model.dao.PublicArticleDAO;

public class PublicArticleBO {
    private static final int PAGE_SIZE = 10;
    private final PublicArticleDAO dao = new PublicArticleDAO();

    public long countPages(String q, Long categoryId) throws SQLException {
        long count = dao.countPublished(q, categoryId);
        return count == 0 ? 0 : (count - 1) / PAGE_SIZE + 1;
    }

    public List<PublishedArticle> search(String q, Long categoryId, long page) throws SQLException {
        return dao.findPublished(q, categoryId, PAGE_SIZE, (page - 1) * PAGE_SIZE);
    }

    public PublishedArticle findPublishedById(long id) throws SQLException {
        return dao.findPublishedById(id);
    }
}
