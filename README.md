# Báo điện tử

Khách có thể đọc báo, tìm theo tiêu đề và lọc chuyên mục mà không cần tài khoản. Phóng viên có thể soạn, sửa và gửi bài để duyệt. Quản trị viên đăng nhập để quản lý chuyên mục, xem trước, duyệt, trả và gỡ bài.

## Chạy bằng Docker Compose

Cài Docker Desktop với WSL2 và bật chế độ Linux containers trên Windows, hoặc dùng Docker Engine với Compose v2 trở lên trên Linux. Kiểm tra bằng `docker version` và `docker compose version`. Maven, Java, Tomcat và MySQL chạy trong container khi dùng cách này.

### Thiết lập lần đầu

Clone repo và vào thư mục dự án.

```powershell
git clone https://github.com/DamPhuQuy/Digital-news.git
Set-Location Digital-news
```

Tạo file cấu hình cho máy của bạn.

```powershell
if (-not (Test-Path .env)) { Copy-Item .env.example .env }
```

Mở `.env` và điền hai mật khẩu ngẫu nhiên riêng vào `NEWS_DOCKER_ROOT_PASSWORD` và `NEWS_DOCKER_DB_PASSWORD`. Dùng chuỗi dài chỉ gồm chữ và số để tương thích với trình khởi tạo của image MySQL, chẳng hạn hai chuỗi hex 64 ký tự. Dùng mật khẩu khác với MySQL cài trên máy. Giữ `.env` trên máy cá nhân và không chia sẻ qua Git. Nhóm biến `NEWS_DB_*` trong mẫu dùng cho Tomcat chạy trực tiếp. Compose tự đặt URL JDBC `jdbc:mysql://db:3306/news_db?sslMode=REQUIRED` và tài khoản `news_app` trong container web.

```powershell
docker compose config --quiet
docker compose up -d --build --wait
docker compose ps
```

Mở [trang chủ Docker](http://127.0.0.1:8080/news/). Maven biên dịch và chạy pha test khi đóng gói `news.war`. Image `digital-news-web:1.0-snapshot` được build tại máy, dùng Tomcat 10.1 và Java 17 để triển khai WAR dưới `/news/`.

### Cổng và MySQL Workbench

| Kết nối | Địa chỉ mặc định |
| --- | --- |
| Website Docker | `127.0.0.1:8080/news/` |
| MySQL Docker từ máy host | `127.0.0.1:3308` |
| MySQL Docker từ container web | `db:3306` |
| XAMPP/MariaDB cài trên Windows | Cổng `3306` nếu đang chạy |
| MySQL84 cài trên Windows | Cổng `3307` theo cấu hình máy phát triển |

Nếu `8080` đang được Tomcat local dùng, đặt `NEWS_WEB_PORT=8081` trong `.env` rồi mở `/news/` ở cổng mới. Nếu `3308` bận, đặt `NEWS_MYSQL_PORT=3309` và cập nhật cổng trong Workbench. Chạy lại `docker compose up -d --wait` sau khi đổi cổng. Giữ nguyên cổng JDBC nội bộ `db:3306` và cấu hình của các dịch vụ local. Cả hai cổng Docker chỉ lắng nghe trên `127.0.0.1` của máy host.

Trong MySQL Workbench, chọn **Standard (TCP/IP)**. Điền hostname `127.0.0.1`, cổng `3308` hoặc `NEWS_MYSQL_PORT`, username `news_app`, default schema `news_db` và mật khẩu `NEWS_DOCKER_DB_PASSWORD`. Chọn **Require** trong phần SSL. JDBC và Workbench dùng TLS với chứng chỉ do MySQL tự tạo cho môi trường phát triển. Tài khoản `root` của Docker chỉ dùng qua socket trong container để quản trị.

### Theo dõi và cập nhật

```powershell
docker compose ps
docker compose logs --tail=100 db web
docker compose logs -f web
docker inspect --format '{{.State.Health.Status}}' (docker compose ps -q db)
docker compose up -d --build --wait
docker compose stop
docker compose up -d --wait
docker compose down
```

MySQL chỉ báo `healthy` sau khi `news_app` đăng nhập qua TCP và truy vấn được bảng `categories`. Compose khởi động `web` sau khi điều kiện này đạt. Hai container giao tiếp qua mạng bridge riêng của dự án. Khi thay đổi Java, JSP hoặc CSS, chạy lại lệnh `up` có `--build` để đóng gói WAR mới.

Volume `digital-news_mysql-data` lưu dữ liệu tại `/var/lib/mysql`. Khi khởi tạo volume mới, image MySQL dùng `MYSQL_DATABASE`, `MYSQL_USER` và `MYSQL_PASSWORD` để tạo `news_db` và tài khoản `news_app`. Image cấp `ALL PRIVILEGES` trong phạm vi `news_db`, không kèm quyền cấp lại. MySQL sử dụng collation `utf8mb4_unicode_ci` theo schema và lần lượt nạp `schema.sql`, `seed.sql`. Dữ liệu seed chỉ dành cho development.

Với volume đã có dữ liệu, MySQL giữ nguyên dữ liệu, tài khoản và quyền hiện tại. Các biến khởi tạo và file SQL chỉ áp dụng cho volume mới. Để đổi mật khẩu trên volume đang dùng, thực hiện `ALTER USER` trong MySQL và cập nhật `.env` tương ứng trước khi dựng lại container.

**Cảnh báo** `docker compose down` giữ dữ liệu. Tùy chọn `--volumes` (hoặc `-v`) xóa volume MySQL của dự án và làm mất dữ liệu trong volume đó.

### Sao lưu và phục hồi dữ liệu Docker

Nhập mật khẩu `NEWS_DOCKER_ROOT_PASSWORD` tại lời nhắc của MySQL. `mysqldump` tạo bản sao nhất quán cho các bảng InnoDB. Chỉ chép file ra máy host sau khi `mysqldump` thành công và giữ file ở nơi riêng vì file chứa dữ liệu ứng dụng.

```powershell
docker compose exec db mysqldump --user=root --password --single-transaction --no-tablespaces --set-gtid-purged=OFF --default-character-set=utf8mb4 --result-file=/tmp/news-db-backup.sql --databases news_db
docker compose cp db:/tmp/news-db-backup.sql ./news-db-backup.sql
docker compose exec db rm /tmp/news-db-backup.sql
```

Bản dump thay thế các bảng ứng dụng tương ứng khi phục hồi. Kiểm tra đúng dự án Docker và sao lưu dữ liệu đang có trước khi nhập. Với bản dump trên, tài khoản và quyền MySQL tiếp tục dùng cấu hình của volume đích.

```powershell
docker compose up -d --wait db
docker compose stop web
docker compose cp ./news-db-backup.sql db:/tmp/news-db-restore.sql
docker compose exec db mysql --user=root --password --default-character-set=utf8mb4 --execute='SOURCE /tmp/news-db-restore.sql'
```

Sau khi nhập thành công, kiểm tra dữ liệu rồi chạy các lệnh sau.

```powershell
docker compose exec db rm /tmp/news-db-restore.sql
docker compose up -d --wait
```

## Chạy trên Tomcat

Dùng JDK 17, Maven 3.9+, Tomcat 10.1 và MySQL 8. Tomcat 9 không chạy được WAR này vì dùng namespace `javax.servlet`.

Nếu dùng MySQL84 ở cổng `3307`, thêm `--host=127.0.0.1 --port=3307` khi gọi `mysql` và đặt `NEWS_DB_URL=jdbc:mysql://127.0.0.1:3307/news_db` trong `.env`.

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
   GRANT INSERT, UPDATE, DELETE ON news_db.articles TO 'news_app'@'localhost';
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

- DAO lấy kết nối từ `vn.news.util.DBConnection.getConnection()` và đóng bằng `try-with-resources`.
- `new vn.news.model.bo.CategoryBO().findAll()` trả `List<Category>`. Đặt danh sách vào request attribute `categories` trước khi dùng `WEB-INF/views/common/header.jsp`. Dùng cùng danh sách cho menu và ô chọn chuyên mục. Đặt `pageTitle` nếu muốn đổi tiêu đề tab.
- Session lưu `currentUser` kiểu `vn.news.model.bean.User` với `getId()`, `getDisplayName()` và `getRole()`. Servlet phóng viên lấy ID tác giả từ `((User) req.getSession(false).getAttribute("currentUser")).getId()`. Sau khi đăng nhập, admin về `/admin/reviews` và phóng viên về `/reporter/articles`.
- `AuthFilter` xác thực vai trò cho mọi request nội bộ và kiểm tra `csrfToken` trước khi chuyển POST vào Servlet. Dùng hidden input sau trong mỗi form POST. Trang JSP cần taglib JSTL `c`.

  ```jsp
  <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}' />">
  ```

- Nếu một Servlet POST nằm ngoài hai nhóm URL nội bộ, gọi `vn.news.util.CsrfToken.isValid(req)` trước khi ghi dữ liệu và trả HTTP 403 khi token không hợp lệ.
- Bài bị trả hoặc gỡ có `status = REJECTED` và lý do ở `articles.rejection_reason`. Phóng viên hiển thị cột này ở danh sách bài của tác giả và xóa lý do khi gửi duyệt lại.
