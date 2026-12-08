package vn.news.model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import vn.news.model.bean.Category;
import vn.news.util.DBConnection;

public class CategoryDAO {
    public List<Category> findAll() throws SQLException {
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("SELECT id, name FROM categories ORDER BY name, id");
             ResultSet rows = stmt.executeQuery()) {
            List<Category> categories = new ArrayList<>();
            while (rows.next()) {
                categories.add(new Category(rows.getLong("id"), rows.getString("name")));
            }
            return categories;
        }
    }

    public void insert(String name) throws SQLException {
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("INSERT INTO categories (name) VALUES (?)")) {
            stmt.setString(1, name);
            stmt.executeUpdate();
        }
    }

    public boolean rename(long id, String name) throws SQLException {
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("UPDATE categories SET name = ? WHERE id = ?")) {
            stmt.setString(1, name);
            stmt.setLong(2, id);
            return stmt.executeUpdate() != 0;
        }
    }

    public boolean delete(long id) throws SQLException {
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("DELETE FROM categories WHERE id = ?")) {
            stmt.setLong(1, id);
            return stmt.executeUpdate() != 0;
        }
    }
}
