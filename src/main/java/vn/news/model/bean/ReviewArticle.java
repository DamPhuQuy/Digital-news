package vn.news.model.bean;

import java.util.Date;
import vn.news.util.ImageUrl;

public class ReviewArticle {
    private final long id;
    private final String title;
    private final String authorName;
    private final String categoryName;
    private final String status;
    private String summary;
    private String content;
    private String imageUrl;
    private Date publishedAt;

    public ReviewArticle(long id, String title, String authorName, String categoryName, String status) {
        this.id = id;
        this.title = title;
        this.authorName = authorName;
        this.categoryName = categoryName;
        this.status = status;
    }

    public long getId() { return id; }
    public String getTitle() { return title; }
    public String getAuthorName() { return authorName; }
    public String getCategoryName() { return categoryName; }
    public String getStatus() { return status; }
    public String getSummary() { return summary; }
    public void setSummary(String summary) { this.summary = summary; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String value) { this.imageUrl = ImageUrl.httpUrlOrNull(value); }
    public Date getPublishedAt() { return publishedAt; }
    public void setPublishedAt(Date publishedAt) { this.publishedAt = publishedAt; }
}
