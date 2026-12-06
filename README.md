# Báo điện tử

Phần TV1 gồm trang đọc báo, tìm theo tiêu đề, lọc chuyên mục và quản lý chuyên mục. Khách không cần tài khoản để đọc báo.

## Chạy trên Tomcat

Dùng JDK 17, Maven 3.9+, Tomcat 10.1 và MySQL 8. Tomcat 9 không chạy được WAR này vì dùng namespace `javax.servlet`.

1. Từ thư mục dự án, nhập hai file SQL theo thứ tự vào **MySQL cục bộ chưa có bảng của ứng dụng**. Schema tạo database `news_db`. Chỉ nhập seed một lần.

   ```sh
   mysql --default-character-set=utf8mb4 -u root -p < sql/schema.sql
   mysql --default-character-set=utf8mb4 -u root -p < sql/seed.sql
   ```

2. Tạo tài khoản MySQL riêng cho ứng dụng. Chạy các lệnh sau trong MySQL với quyền quản trị. Thay mật khẩu ví dụ trước khi chạy.

   ```sql
   CREATE USER 'news_app'@'localhost' IDENTIFIED BY 'thay-bang-mat-khau-rieng';
   GRANT SELECT ON news_db.* TO 'news_app'@'localhost';
   GRANT INSERT, UPDATE, DELETE ON news_db.categories TO 'news_app'@'localhost';
   ```

3. Từ thư mục dự án, tạo `.env` nếu chưa có:

   ```sh
   cp .env.example .env
   ```

   Điền mật khẩu MySQL ở bước 2 vào `NEWS_DB_PASSWORD`. Dùng dấu nháy kép nếu mật khẩu chứa `#` hoặc khoảng trắng. Nếu đã sao chép mẫu cũ, bỏ dấu nháy đơn quanh các giá trị hoặc đổi sang nháy kép.

   Ứng dụng đọc `.env` từ thư mục làm việc của Tomcat khi mở kết nối lần đầu. Khởi động Tomcat từ thư mục chứa `.env`; nếu dùng IDE, đặt *working directory* về thư mục đó. Biến môi trường có sẵn được ưu tiên hơn `.env`.

4. Đặt `CATALINA_HOME` thành đường dẫn tới Tomcat, rồi đóng gói và chạy. Nếu đã đặt `CATALINA_BASE` riêng, chép WAR vào `webapps` của base đó.

   ```sh
   mvn package
   cp target/news.war "${CATALINA_BASE:-$CATALINA_HOME}/webapps/"
   "$CATALINA_HOME/bin/catalina.sh" run
   ```

5. Mở [trang chủ](http://localhost:8080/news/). Seed có 12 bài đã đăng. Trang đầu có 10 bài, trang sau có 2. Thử [tìm “cơ sở dữ liệu” trong Công nghệ](http://localhost:8080/news/home?q=c%C6%A1+s%E1%BB%9F+d%E1%BB%AF+li%E1%BB%87u&categoryId=1). Bài nháp [`/news/article?id=13`](http://localhost:8080/news/article?id=13) phải trả 404.

## Bàn giao cho TV2 và TV3

- DAO lấy kết nối từ `vn.news.util.DBConnection.getConnection()` và đóng bằng `try-with-resources`. Khi ghép phần viết và duyệt bài, cấp thêm quyền ghi trên `news_db.articles` cho tài khoản ứng dụng.
- `new vn.news.model.bo.CategoryBO().findAll()` trả `List<Category>`. Đặt danh sách vào request attribute `categories` trước khi dùng `WEB-INF/views/common/header.jsp`. Dùng cùng danh sách cho menu và ô chọn chuyên mục. Đặt `pageTitle` nếu muốn đổi tiêu đề tab.
- `/admin/categories` đọc `currentUser.role` từ session. TV3 cung cấp `/login`, lưu `currentUser` sau khi xác thực và hủy session khi đăng xuất. Form quản lý gửi `csrfToken` trùng với token trong session. Không có đường đăng nhập tắt trong phần TV1.
- Seed có `admin@news.test` (ADMIN), `reporter1@news.test` và `reporter2@news.test` (REPORTER). Đây là tài khoản demo cục bộ. Seed chỉ ghi hash BCrypt, không cung cấp mật khẩu rõ. TV2 và TV3 cần thống nhất mật khẩu demo khi tích hợp đăng nhập.
