# Báo điện tử

Khách có thể đọc báo, tìm theo tiêu đề và lọc chuyên mục mà không cần tài khoản. Quản trị viên đăng nhập để quản lý chuyên mục, xem trước, duyệt, trả và gỡ bài.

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
   GRANT UPDATE ON news_db.articles TO 'news_app'@'localhost';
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

## Tài khoản demo và kiểm tra duyệt bài

Mở [trang đăng nhập](http://localhost:8080/news/login). Các mật khẩu dưới đây khớp với hash BCrypt trong `sql/seed.sql` và chỉ dùng cho cơ sở dữ liệu demo cục bộ. Nếu đã nhập seed cũ, hãy dùng một cơ sở dữ liệu demo mới được tạo từ schema và seed hiện tại để thử các tài khoản này.

| Email | Mật khẩu demo | Vai trò |
|---|---|---|
| `admin@news.test` | `DemoAdmin2026!` | ADMIN |
| `reporter1@news.test` | `DemoReporter1!` | REPORTER |
| `reporter2@news.test` | `DemoReporter2!` | REPORTER |

1. Đăng nhập bằng tài khoản admin. Ở **Chờ duyệt**, mở một bài để xem toàn văn. Thử **Trả bài** với lý do ở một bài và **Duyệt và đăng** ở bài còn lại.
2. Mở **Bài đã đăng**, xem lại bài vừa duyệt rồi **Gỡ bài** với lý do. Bài biến mất khỏi trang chủ và kết quả tìm kiếm. URL chi tiết cũ trả HTTP 404.
3. Đăng xuất rồi mở lại `/admin/reviews`. Ứng dụng chuyển về trang đăng nhập. Tài khoản phóng viên truy cập URL admin sẽ nhận HTTP 403.

## Bàn giao tích hợp

- DAO lấy kết nối từ `vn.news.util.DBConnection.getConnection()` và đóng bằng `try-with-resources`. Khi ghép phần viết bài của TV2, cấp thêm quyền `INSERT, DELETE` trên `news_db.articles` cho tài khoản ứng dụng.
- `new vn.news.model.bo.CategoryBO().findAll()` trả `List<Category>`. Đặt danh sách vào request attribute `categories` trước khi dùng `WEB-INF/views/common/header.jsp`. Dùng cùng danh sách cho menu và ô chọn chuyên mục. Đặt `pageTitle` nếu muốn đổi tiêu đề tab.
- Session lưu `currentUser` kiểu `vn.news.model.bean.User` với `getId()`, `getDisplayName()` và `getRole()`. Servlet phóng viên lấy ID tác giả từ `((User) req.getSession(false).getAttribute("currentUser")).getId()`. Sau khi đăng nhập, admin về `/admin/reviews` và phóng viên về `/reporter/articles`.
- `AuthFilter` xác thực vai trò cho mọi request nội bộ và kiểm tra `csrfToken` trước khi chuyển POST vào Servlet. Dùng hidden input sau trong mỗi form POST. Trang JSP cần taglib JSTL `c`.

  ```jsp
  <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
  ```

- Nếu một Servlet POST nằm ngoài hai nhóm URL nội bộ, gọi `vn.news.util.CsrfToken.isValid(req)` trước khi ghi dữ liệu và trả HTTP 403 khi token không hợp lệ.
- Bài bị trả hoặc gỡ có `status = REJECTED` và lý do ở `articles.rejection_reason`. Phóng viên hiển thị cột này ở danh sách bài của tác giả và xóa lý do khi gửi duyệt lại.
