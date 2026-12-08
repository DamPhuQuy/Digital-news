package vn.news.model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import vn.news.model.bean.User;
import vn.news.util.DBConnection;

public class UserDAO {
    public record Credentials(User user, String passwordHash) {}

    public Credentials findByEmail(String email) throws SQLException {
        String sql = "SELECT id, display_name, role, password_hash FROM users WHERE email = ?";
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setString(1, email);
            try (ResultSet rows = stmt.executeQuery()) {
                if (!rows.next()) return null;
                User user = new User(rows.getLong("id"), rows.getString("display_name"), rows.getString("role"));
                return new Credentials(user, rows.getString("password_hash"));
            }
        }
    }
}
