package com.flashcard.model;

import java.sql.Timestamp;

/**
 * Model đại diện cho thẻ học từ vựng tiếng Anh (Flashcard).
 */
public class Flashcard {
    private int id;
    private int deckId;
    private String word;
    private String phonetic;
    private String wordType; // noun, verb, adjective, idiom, etc.
    private String meaning;
    private String definition;
    private String example;
    private String exampleMeaning;
    private String synonyms;
    private String imageUrl;
    private Timestamp createdAt;

    // Trạng thái học tập của user hiện tại với thẻ này
    private String userStatus; // 'NEW', 'LEARNING', 'MASTERED'
    private int userRating;     // 1, 2, 3

    public Flashcard() {
    }

    public Flashcard(int id, int deckId, String word, String phonetic, String wordType, String meaning,
                     String definition, String example, String exampleMeaning, String synonyms,
                     String imageUrl, Timestamp createdAt) {
        this.id = id;
        this.deckId = deckId;
        this.word = word;
        this.phonetic = phonetic;
        this.wordType = wordType;
        this.meaning = meaning;
        this.definition = definition;
        this.example = example;
        this.exampleMeaning = exampleMeaning;
        this.synonyms = synonyms;
        this.imageUrl = imageUrl;
        this.createdAt = createdAt;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getDeckId() {
        return deckId;
    }

    public void setDeckId(int deckId) {
        this.deckId = deckId;
    }

    public String getWord() {
        return word;
    }

    public void setWord(String word) {
        this.word = word;
    }

    public String getPhonetic() {
        return phonetic;
    }

    public void setPhonetic(String phonetic) {
        this.phonetic = phonetic;
    }

    public String getWordType() {
        return wordType;
    }

    public void setWordType(String wordType) {
        this.wordType = wordType;
    }

    public String getMeaning() {
        return meaning;
    }

    public void setMeaning(String meaning) {
        this.meaning = meaning;
    }

    public String getDefinition() {
        return definition;
    }

    public void setDefinition(String definition) {
        this.definition = definition;
    }

    public String getExample() {
        return example;
    }

    public void setExample(String example) {
        this.example = example;
    }

    public String getExampleMeaning() {
        return exampleMeaning;
    }

    public void setExampleMeaning(String exampleMeaning) {
        this.exampleMeaning = exampleMeaning;
    }

    public String getSynonyms() {
        return synonyms;
    }

    public void setSynonyms(String synonyms) {
        this.synonyms = synonyms;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }

    public String getUserStatus() {
        return userStatus;
    }

    public void setUserStatus(String userStatus) {
        this.userStatus = userStatus;
    }

    public int getUserRating() {
        return userRating;
    }

    public void setUserRating(int userRating) {
        this.userRating = userRating;
    }
}
