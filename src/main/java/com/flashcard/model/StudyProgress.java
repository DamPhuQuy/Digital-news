package com.flashcard.model;

import java.sql.Timestamp;

/**
 * Model ghi nhận tiến độ ghi nhớ thẻ từ của người học.
 */
public class StudyProgress {
    private int id;
    private int userId;
    private int cardId;
    private int deckId;
    private String status; // 'NEW', 'LEARNING', 'MASTERED'
    private int rating;     // 1: Khó/Chưa nhớ, 2: Tạm ổn, 3: Rất dễ/Đã thuộc
    private int reviewCount;
    private Timestamp lastReviewed;

    public StudyProgress() {
    }

    public StudyProgress(int id, int userId, int cardId, int deckId, String status, int rating, int reviewCount, Timestamp lastReviewed) {
        this.id = id;
        this.userId = userId;
        this.cardId = cardId;
        this.deckId = deckId;
        this.status = status;
        this.rating = rating;
        this.reviewCount = reviewCount;
        this.lastReviewed = lastReviewed;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getCardId() {
        return cardId;
    }

    public void setCardId(int cardId) {
        this.cardId = cardId;
    }

    public int getDeckId() {
        return deckId;
    }

    public void setDeckId(int deckId) {
        this.deckId = deckId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public int getReviewCount() {
        return reviewCount;
    }

    public void setReviewCount(int reviewCount) {
        this.reviewCount = reviewCount;
    }

    public Timestamp getLastReviewed() {
        return lastReviewed;
    }

    public void setLastReviewed(Timestamp lastReviewed) {
        this.lastReviewed = lastReviewed;
    }
}
