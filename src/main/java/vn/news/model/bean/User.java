package vn.news.model.bean;

import java.io.Serializable;

public final class User implements Serializable {
    private static final long serialVersionUID = 1L;

    public static final String ADMIN = "ADMIN";
    public static final String REPORTER = "REPORTER";

    private final long id;
    private final String displayName;
    private final String role;

    public User(long id, String displayName, String role) {
        this.id = id;
        this.displayName = displayName;
        this.role = role;
    }

    public long getId() { return id; }
    public String getDisplayName() { return displayName; }
    public String getRole() { return role; }
}
