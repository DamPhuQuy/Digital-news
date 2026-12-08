package vn.news.model.bean;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class PublishedArticleTest {
    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {"https://example.test/bad path", "file:///photo.jpg"})
    void omitsMissingOrInvalidImages(String value) {
        PublishedArticle article = new PublishedArticle();
        String valid = "https://example.test/photo.jpg";
        article.setImageUrl(valid);
        assertEquals(valid, article.getImageUrl());
        article.setImageUrl(value);
        assertNull(article.getImageUrl());
    }
}
