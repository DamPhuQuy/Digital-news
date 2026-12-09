package vn.news.model.bo;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;
import vn.news.model.bean.Article;
import vn.news.model.bean.ArticleStatus;

class ReporterArticleBOTest {
    @Test
    void trimsFieldsAndKeepsParagraphsWithOptionalFieldsEmpty() {
        Article article = validArticle();
        article.setTitle("\u00a0   Tiêu đề tiếng Việt  ");
        article.setSummary(null);
        article.setImageUrl("   ");
        article.setContent("\nĐoạn đầu\n\nĐoạn tiếp theo\n");

        ReporterArticleBO.validateFields(article);

        assertEquals("Tiêu đề tiếng Việt", article.getTitle());
        assertEquals("Đoạn đầu\n\nĐoạn tiếp theo", article.getContent());
        assertEquals("", article.getSummary());
        assertNull(article.getImageUrl());
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"\t  \n", "\u00a0\u2007"})
    void rejectsBlankTitlesAndContent(String blank) {
        Article article = validArticle();
        article.setTitle(blank);
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
        article.setTitle("Tiêu đề");
        article.setContent(blank);
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
    }

    @Test
    void requiresPositiveCategoryId() {
        Article article = validArticle();
        article.setCategoryId(0);
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
        article.setCategoryId(-2);
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
    }

    @Test
    void enforcesCharacterLimitsOnTextColumns() {
        Article article = validArticle();
        String emoji = "\ud83d\ude42";
        article.setTitle(emoji.repeat(255));
        article.setSummary(emoji.repeat(500));
        assertDoesNotThrow(() -> ReporterArticleBO.validateFields(article));

        article.setTitle(emoji.repeat(256));
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
        article.setTitle("Tiêu đề");
        article.setSummary(emoji.repeat(501));
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
    }

    @Test
    void measuresContentInUtf8Bytes() {
        Article article = validArticle();
        String contentAtLimit = "\ud83d\ude42".repeat(16_383) + "xyz";
        article.setContent(contentAtLimit);
        assertDoesNotThrow(() -> ReporterArticleBO.validateFields(article));

        article.setContent(contentAtLimit + "a");
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
    }

    @ParameterizedTest
    @ValueSource(strings = {"/anh.png", "https:/anh.png", "file:///anh.png", "https://user@example.test/a",
            "https://example.test:70000/a", "//example.test/a.jpg", "/assets/news/../a.jpg",
            "/assets/news/%2e%2e/a.jpg", "/assets/news/sub/a.jpg", "/assets/news/a.svg",
            "/assets/news/a.jpg?url=https://example.test"})
    void rejectsInvalidImageUrls(String value) {
        Article article = validArticle();
        article.setImageUrl(value);
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
    }

    @ParameterizedTest
    @ValueSource(strings = {"/assets/news/sample-1.jpg", "/assets/news/example.png", "/assets/news/item.webp"})
    void acceptsPackagedImages(String path) {
        Article article = validArticle();
        article.setImageUrl(path);
        ReporterArticleBO.validateFields(article);
        assertEquals(path, article.getImageUrl());
    }

    @Test
    void acceptsAnAbsoluteHttpImageWithinTheColumnLimit() {
        Article article = validArticle();
        String prefix = "https://example.test/";
        String url = prefix + "a".repeat(2_048 - prefix.length());
        article.setImageUrl("  " + url + "  ");
        ReporterArticleBO.validateFields(article);
        assertEquals(url, article.getImageUrl());

        article.setImageUrl(url + "a");
        assertThrows(IllegalArgumentException.class, () -> ReporterArticleBO.validateFields(article));
    }

    @Test
    void permitsReporterActionsOnlyForDraftsAndRejectedArticles() {
        assertTrue(ArticleStatus.DRAFT.isEditable());
        assertTrue(ArticleStatus.REJECTED.isEditable());
        assertFalse(ArticleStatus.PENDING.isEditable());
        assertFalse(ArticleStatus.PUBLISHED.isEditable());
    }

    private static Article validArticle() {
        Article article = new Article();
        article.setTitle("Tiêu đề");
        article.setContent("Nội dung");
        article.setCategoryId(1);
        return article;
    }
}
