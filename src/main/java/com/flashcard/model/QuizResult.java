package com.flashcard.model;

import java.sql.Timestamp;

/**
 * Model ghi nhận kết quả bài kiểm tra trắc nghiệm của học viên.
 */
public class QuizResult {
    private int id;
    private int userId;
    private int deckId;
    private int score;
    private int totalQuestions;
    private int timeTakenSeconds;
    private Timestamp createdAt;

    // Trường bổ trợ hiển thị
    private String deckTitle;

    public QuizResult() {
    }

    public QuizResult(int id, int userId, int deckId, int score, int totalQuestions, int timeTakenSeconds, Timestamp createdAt) {
        this.id = id;
        this.userId = userId;
        this.deckId = deckId;
        this.score = score;
        this.totalQuestions = totalQuestions;
        this.timeTakenSeconds = timeTakenSeconds;
        this.createdAt = createdAt;
    }

    public int getPercentage() {
        if (totalQuestions <= 0) return 0;
        return (int) Math.round(((double) score / totalQuestions) * 100);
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

    public int getDeckId() {
        return deckId;
    }

    public void setDeckId(int deckId) {
        this.deckId = deckId;
    }

    public int getScore() {
        return score;
    }

    public void setScore(int score) {
        this.score = score;
    }

    public int getTotalQuestions() {
        return totalQuestions;
    }

    public void setTotalQuestions(int totalQuestions) {
        this.totalQuestions = totalQuestions;
    }

    public int getTimeTakenSeconds() {
        return timeTakenSeconds;
    }

    public void setTimeTakenSeconds(int timeTakenSeconds) {
        this.timeTakenSeconds = timeTakenSeconds;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getDeckTitle() {
        return deckTitle;
    }

    public void setDeckTitle(String deckTitle) {
        this.deckTitle = deckTitle;
    }
}
