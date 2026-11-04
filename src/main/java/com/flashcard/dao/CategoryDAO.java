package com.flashcard.dao;

import com.flashcard.model.Category;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * CategoryDAO - Lớp thao tác dữ liệu bảng categories (Danh mục chủ đề từ vựng).
 */
public class CategoryDAO {

    /**
     * Lấy danh sách toàn bộ danh mục từ vựng.
     */
    public List<Category> findAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM categories ORDER BY id ASC";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                Category c = new Category();
                c.setId(rs.getInt("id"));
                c.setName(rs.getString("name"));
                c.setDescription(rs.getString("description"));
                c.setIcon(rs.getString("icon"));
                c.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(c);
            }
        } catch (SQLException e) {
            System.err.println("[CategoryDAO] Lỗi findAll: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return list;
    }

    /**
     * Lấy thông tin danh mục theo ID.
     */
    public Category findById(int id) {
        String sql = "SELECT * FROM categories WHERE id = ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBContext.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            rs = ps.executeQuery();

            if (rs.next()) {
                Category c = new Category();
                c.setId(rs.getInt("id"));
                c.setName(rs.getString("name"));
                c.setDescription(rs.getString("description"));
                c.setIcon(rs.getString("icon"));
                c.setCreatedAt(rs.getTimestamp("created_at"));
                return c;
            }
        } catch (SQLException e) {
            System.err.println("[CategoryDAO] Lỗi findById: " + e.getMessage());
        } finally {
            DBContext.close(conn, ps, rs);
        }
        return null;
    }
}
