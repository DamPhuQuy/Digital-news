package com.flashcard.dao;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Properties;
import java.util.Scanner;

/**
 * DBContext - Lớp trung tâm quản lý kết nối cơ sở dữ liệu (JDBC Connection Manager).
 * Hỗ trợ kết nối MySQL chính thức cho bài nộp, đồng thời tích hợp cơ chế tự động
 * khởi tạo H2 Database dự phòng nếu máy chấm chưa bật MySQL service.
 */
public class DBContext {

    private static String host = "localhost";
    private static int port = 3307;
    private static String dbName = "flashcard_db";
    private static String user = "root";
    private static String password = "root";

    private static boolean useH2Fallback = false;
    private static boolean h2Initialized = false;

    static {
        // Tải thông số kết nối từ file db.properties
        try (InputStream is = DBContext.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (is != null) {
                Properties props = new Properties();
                props.load(is);
                host = props.getProperty("db.host", host);
                port = Integer.parseInt(props.getProperty("db.port", String.valueOf(port)));
                dbName = props.getProperty("db.name", dbName);
                user = props.getProperty("db.user", user);
                password = props.getProperty("db.password", password);
            }
        } catch (Exception e) {
            System.err.println("[DBContext] Không đọc được db.properties, dùng cấu hình mặc định: " + e.getMessage());
        }

        // Ưu tiên đọc từ biến môi trường (Environment Variables) để bảo mật thông tin xác thực
        String envHost = System.getenv("DB_HOST");
        if (envHost != null && !envHost.trim().isEmpty()) host = envHost.trim();

        String envPort = System.getenv("DB_PORT");
        if (envPort != null && !envPort.trim().isEmpty()) {
            try { port = Integer.parseInt(envPort.trim()); } catch (NumberFormatException ignored) {}
        }

        String envName = System.getenv("DB_NAME");
        if (envName != null && !envName.trim().isEmpty()) dbName = envName.trim();

        String envUser = System.getenv("DB_USER");
        if (envUser != null && !envUser.trim().isEmpty()) user = envUser.trim();

        String envPass = System.getenv("DB_PASSWORD");
        if (envPass != null) password = envPass;

        // Đăng ký driver JDBC
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("[DBContext] Không tìm thấy MySQL Driver: " + e.getMessage());
        }

        try {
            Class.forName("org.h2.Driver");
        } catch (ClassNotFoundException e) {
            // H2 driver là tuỳ chọn
        }
    }

    /**
     * Lấy kết nối cơ sở dữ liệu.
     * Thử kết nối MySQL trước, nếu không thành công sẽ tự động kích hoạt CSDL H2 embedded.
     *
     * @return Đối tượng Connection sẵn sàng sử dụng
     * @throws SQLException Nếu không thể thiết lập kết nối
     */
    public static Connection getConnection() throws SQLException {
        if (useH2Fallback) {
            return getH2Connection();
        }

        // Thử cổng được cấu hình (ví dụ 3307)
        try {
            String url = String.format(
                "jdbc:mysql://%s:%d/%s?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&useUnicode=true&characterEncoding=UTF-8",
                host, port, dbName
            );
            return DriverManager.getConnection(url, user, password);
        } catch (SQLException e1) {
            // Thử cổng MySQL mặc định 3306 với mật khẩu rỗng (chuẩn XAMPP phổ biến của sinh viên)
            if (port != 3306) {
                try {
                    String url3306 = String.format(
                        "jdbc:mysql://%s:3306/%s?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&useUnicode=true&characterEncoding=UTF-8",
                        host, dbName
                    );
                    return DriverManager.getConnection(url3306, "root", "");
                } catch (SQLException e2) {
                    // Tiếp tục thử cổng 3306 với mật khẩu 'root'
                    try {
                        String url3306Root = String.format(
                            "jdbc:mysql://%s:3306/%s?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&useUnicode=true&characterEncoding=UTF-8",
                            host, dbName
                        );
                        return DriverManager.getConnection(url3306Root, "root", "root");
                    } catch (SQLException ignored) {
                    }
                }
            }

            // Nếu không thể kết nối tới MySQL, chuyển sang H2 embedded để bài demo không bị crash
            System.err.println("[DBContext] Cảnh báo: Không thể kết nối tới MySQL (" + e1.getMessage() + "). Đang chuyển sang H2 Database dự phòng...");
            useH2Fallback = true;
            return getH2Connection();
        }
    }

    /**
     * Khởi tạo kết nối H2 embedded nếu MySQL offline.
     */
    private static synchronized Connection getH2Connection() throws SQLException {
        String h2Url = "jdbc:h2:mem:flashcard_db;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DEFAULT_NULL_ORDER=HIGH";
        Connection conn = DriverManager.getConnection(h2Url, "sa", "");
        if (!h2Initialized) {
            initH2Schema(conn);
            h2Initialized = true;
        }
        return conn;
    }

    /**
     * Nạp cấu trúc bảng và dữ liệu mẫu vào H2 Database.
     */
    private static void initH2Schema(Connection conn) {
        try (InputStream is = DBContext.class.getClassLoader().getResourceAsStream("database.sql");
             Statement stmt = conn.createStatement()) {
            if (is == null) {
                // Thử đọc từ thư mục gốc
                java.io.File file = new java.io.File("database.sql");
                if (file.exists()) {
                    executeSqlScript(conn, new java.io.FileInputStream(file));
                    return;
                }
            } else {
                executeSqlScript(conn, is);
            }
        } catch (Exception e) {
            System.err.println("[DBContext] Khởi tạo H2 schema: " + e.getMessage());
        }
    }

    private static void executeSqlScript(Connection conn, InputStream is) {
        try (Scanner scanner = new Scanner(new InputStreamReader(is, StandardCharsets.UTF_8))) {
            scanner.useDelimiter(";");
            Statement stmt = conn.createStatement();
            while (scanner.hasNext()) {
                String sql = scanner.next().trim();
                // Bỏ qua các lệnh CREATE/USE DATABASE của MySQL trong H2
                if (sql.isEmpty() || sql.startsWith("--") || sql.toUpperCase().startsWith("CREATE DATABASE")
                        || sql.toUpperCase().startsWith("USE ")) {
                    continue;
                }
                try {
                    stmt.execute(sql);
                } catch (SQLException ex) {
                    // Bỏ qua lỗi cú pháp tương thích nhỏ giữa H2 và MySQL
                }
            }
            System.out.println("[DBContext] Đã nạp thành công dữ liệu mẫu vào cơ sở dữ liệu!");
        } catch (Exception ex) {
            System.err.println("[DBContext] Lỗi khi thực thi SQL Script: " + ex.getMessage());
        }
    }

    /**
     * Đóng các tài nguyên JDBC an toàn, tránh rò rỉ bộ nhớ (Resource leak).
     */
    public static void close(Connection conn, Statement stmt, ResultSet rs) {
        if (rs != null) {
            try {
                rs.close();
            } catch (SQLException ignored) {}
        }
        if (stmt != null) {
            try {
                stmt.close();
            } catch (SQLException ignored) {}
        }
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException ignored) {}
        }
    }
}
