package vn.news.model.bean;

import java.sql.Timestamp;

public final class ReviewEvent {
    private final String actorName;
    private final ArticleStatus fromStatus;
    private final ArticleStatus toStatus;
    private final Timestamp occurredAt;
    private final String reason;

    public ReviewEvent(String actorName, ArticleStatus fromStatus, ArticleStatus toStatus, Timestamp occurredAt,
                       String reason) {
        this.actorName = actorName;
        this.fromStatus = fromStatus;
        this.toStatus = toStatus;
        this.occurredAt = occurredAt;
        this.reason = reason;
    }

    public String getActorName() { return actorName; }
    public ArticleStatus getFromStatus() { return fromStatus; }
    public ArticleStatus getToStatus() { return toStatus; }
    public Timestamp getOccurredAt() { return occurredAt; }
    public String getReason() { return reason; }
}
