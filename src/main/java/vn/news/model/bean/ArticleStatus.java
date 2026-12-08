package vn.news.model.bean;

public enum ArticleStatus {
    DRAFT("Bản nháp", true),
    PENDING("Chờ duyệt", false),
    PUBLISHED("Đã xuất bản", false),
    REJECTED("Cần chỉnh sửa", true);

    private final String label;
    private final boolean editable;

    ArticleStatus(String label, boolean editable) {
        this.label = label;
        this.editable = editable;
    }

    public String getLabel() {
        return label;
    }

    public boolean isEditable() {
        return editable;
    }
}
