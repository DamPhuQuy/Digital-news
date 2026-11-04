package com.flashcard.model;

import java.util.List;

/**
 * Model đại diện cho một câu hỏi trắc nghiệm từ vựng được sinh tự động từ Flashcard.
 */
public class QuizQuestion {
    private int cardId;
    private String word;
    private String phonetic;
    private String wordType;
    private String prompt;          // Đề bài (ví dụ: "Nghĩa của từ 'Obligate' là gì?" hoặc định nghĩa tiếng Anh)
    private String correctAnswer;   // Đáp án chính xác
    private List<String> options;   // 4 lựa chọn (A, B, C, D)
    private int correctIndex;       // Chỉ số đáp án đúng (0..3)
    private int userSelectedIndex = -1;
    private boolean isCorrect = false;
    private String example;

    public QuizQuestion() {
    }

    public int getCardId() {
        return cardId;
    }

    public void setCardId(int cardId) {
        this.cardId = cardId;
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

    public String getPrompt() {
        return prompt;
    }

    public void setPrompt(String prompt) {
        this.prompt = prompt;
    }

    public String getCorrectAnswer() {
        return correctAnswer;
    }

    public void setCorrectAnswer(String correctAnswer) {
        this.correctAnswer = correctAnswer;
    }

    public List<String> getOptions() {
        return options;
    }

    public void setOptions(List<String> options) {
        this.options = options;
    }

    public int getCorrectIndex() {
        return correctIndex;
    }

    public void setCorrectIndex(int correctIndex) {
        this.correctIndex = correctIndex;
    }

    public int getUserSelectedIndex() {
        return userSelectedIndex;
    }

    public void setUserSelectedIndex(int userSelectedIndex) {
        this.userSelectedIndex = userSelectedIndex;
        this.isCorrect = (userSelectedIndex == correctIndex);
    }

    public boolean isCorrect() {
        return isCorrect;
    }

    public void setCorrect(boolean correct) {
        isCorrect = correct;
    }

    public String getExample() {
        return example;
    }

    public void setExample(String example) {
        this.example = example;
    }
}
