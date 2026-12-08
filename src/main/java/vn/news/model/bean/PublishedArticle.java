package vn.news.model.bean;

import java.util.Date;
import vn.news.util.ImageUrl;

public class PublishedArticle {
    private long id;
    private String title;
    private String summary;
    private String imageUrl;
    private Date publishedAt;
    private String authorName;
    private String categoryName;
    private String content;

    public long getId() { return id; }
    public void setId(long id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getSummary() { return summary; }
    public void setSummary(String summary) { this.summary = summary; }
    public Date getPublishedAt() { return publishedAt; }
    public void setPublishedAt(Date publishedAt) { this.publishedAt = publishedAt; }
    public String getAuthorName() { return authorName; }
    public void setAuthorName(String authorName) { this.authorName = authorName; }
    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImageUrl() { return imageUrl; }

    public void setImageUrl(String value) {
        imageUrl = ImageUrl.isValid(value) ? value : null;
    }
}
