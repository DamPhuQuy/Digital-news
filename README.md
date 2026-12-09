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

### Nâng cấp cơ sở dữ liệu đang sử dụng

Sao lưu theo hướng dẫn bên dưới. Chạy migration trên `news_db` bằng tài khoản có quyền tạo bảng và tham chiếu khóa ngoại, trước khi triển khai WAR mới. Với Compose, chạy từ thư mục dự án và nhập mật khẩu root tại lời nhắc.

```sh
docker compose cp sql/migrations/001_article_review_events.sql db:/tmp/001_article_review_events.sql
docker compose exec db mysql -uroot -p news_db -e 'SOURCE /tmp/001_article_review_events.sql'
docker compose up -d --build --wait web
```

Nếu chạy MySQL trực tiếp, dùng lệnh sau trong Bash. Có thể chạy lại migration. Mỗi bài bắt đầu ghi lịch sử từ lần gửi hoặc quyết định biên tập thành công tiếp theo.

```sh
mysql --default-character-set=utf8mb4 -u root -p news_db < sql/migrations/001_article_review_events.sql
```

Với tài khoản ứng dụng được cấp quyền theo từng bảng, thêm quyền sau khi tạo bảng lịch sử (đổi phần host cho đúng tài khoản).

```sql
GRANT INSERT ON news_db.article_review_events TO 'news_app'@'localhost';
```

Để **nhập thêm tin mẫu** vào DB phát triển sau khi nâng cấp, dùng bản seed đi kèm phiên bản ứng dụng này. Với Compose, chạy hai lệnh sau.

```sh
docker compose cp sql/seed.sql db:/tmp/news-samples.sql
docker compose exec db mysql -uroot -p --default-character-set=utf8mb4 news_db -e 'SOURCE /tmp/news-samples.sql'
```

Với MySQL cục bộ, chạy `mysql --default-character-set=utf8mb4 -u root -p news_db < sql/seed.sql`. Trên DB cũ, chạy migration lịch sử trước vì seed dùng bảng sự kiện để nhận diện bài đã được biên tập. Nhập dữ liệu mẫu là bước tùy chọn cho môi trường demo.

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

Dùng JDK 17, Maven 3.9+, Tomcat 10.1 và MySQL 8.0.19 trở lên (seed dùng cú pháp VALUES ROW). Tomcat 9 không chạy được WAR này vì dùng namespace `javax.servlet`.

Nếu dùng MySQL84 ở cổng `3307`, thêm `--host=127.0.0.1 --port=3307` khi gọi `mysql` và đặt `NEWS_DB_URL=jdbc:mysql://127.0.0.1:3307/news_db` trong `.env`.

1. Từ thư mục dự án, nhập hai file SQL theo thứ tự vào **MySQL cục bộ chưa có bảng của ứng dụng**. Schema tạo database `news_db`.

   ```sh
   mysql --default-character-set=utf8mb4 -u root -p < sql/schema.sql
   mysql --default-character-set=utf8mb4 -u root -p < sql/seed.sql
   ```

2. Tạo tài khoản MySQL riêng cho ứng dụng. Chạy các lệnh sau trong MySQL với quyền quản trị. Thay mật khẩu ví dụ trước khi chạy.

   ```sql
   CREATE USER 'news_app'@'localhost' IDENTIFIED BY 'thay-bang-mat-khau-rieng';
   GRANT SELECT ON news_db.* TO 'news_app'@'localhost';
   GRANT INSERT, UPDATE, DELETE ON news_db.categories TO 'news_app'@'localhost';
   GRANT INSERT ON news_db.article_review_events TO 'news_app'@'localhost';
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

5. Mở [trang chủ](http://localhost:8080/news/). Thử chuyển sang trang 2, lọc theo chuyên mục và tìm một phần tiêu đề đang hiển thị. Chỉ bài đã xuất bản mở được qua URL công khai.

## Tài khoản demo và kiểm tra duyệt bài

Trên DB mới, seed tạo 24 bài thuộc 8 chuyên mục. Độc giả đọc được 18 bài, chia thành hai trang 10 và 8 bài. Sáu tin mới gồm hai bài giáo dục, một bài văn hóa, một bài kinh tế và hai bài thể thao, với nguồn chính từ Bộ GDĐT, UNESCO, Nhóm Ngân hàng Thế giới, FIFA và AFC. Mười hai tin khoa học dùng nguồn NASA. Mỗi tin công khai có 4–5 đoạn và 407–430 đơn vị tách bằng khoảng trắng trong thân bài, tính riêng với tiêu đề, tóm tắt, nguồn và credit. Mỗi phóng viên có thêm một bản nháp, một bài chờ duyệt và một bài cần sửa. Năm ảnh nội bộ minh họa sáu bài. [Nguồn, ngày sự kiện và quyền sử dụng từng ảnh](docs/SOURCES.md)

Seed dùng ID cố định. Trước khi gán bài, seed đối chiếu ID, email, tên hiển thị, vai trò và hash mật khẩu của phóng viên mẫu. Nếu tài khoản đã đổi mật khẩu hoặc thuộc về người khác, các bài phụ thuộc được bỏ qua. Khi trùng ID bài, chỉ 12 tin công khai của ấn bản trước có thể được cập nhật. Điều kiện gồm đúng tác giả và chuyên mục, vẫn đang đăng, ngày tạo bằng ngày đăng, lý do trả trống, chưa có sự kiện duyệt và mã SHA-256 của tiêu đề, tóm tắt, nội dung, URL ảnh khớp bản cũ. Bài đã sửa hoặc ID do bài khác sử dụng được giữ nguyên. Seed giữ nguyên thời điểm đăng của tin cũ. Tin mới dùng thời điểm nhập ở DB địa phương. Ngày sự kiện thực có trong thân bài.

Mở [trang đăng nhập](http://localhost:8080/news/login). Các mật khẩu dưới đây khớp với hash BCrypt trong `sql/seed.sql` và chỉ dùng cho cơ sở dữ liệu demo cục bộ.

| Email | Mật khẩu demo | Vai trò |
|---|---|---|
| `demo.admin@news.test` | `NewsAdmin2026!` | ADMIN |
| `demo.reporter1@news.test` | `NewsReporter1!` | REPORTER |
| `demo.reporter2@news.test` | `NewsReporter2!` | REPORTER |

1. Đăng nhập bằng tài khoản admin. Ở **Chờ duyệt**, mở một bài để xem toàn văn. Thử **Trả bài** với lý do ở một bài và **Duyệt và đăng** ở bài còn lại.
2. Mở **Bài đã đăng**, xem lại bài vừa duyệt rồi **Gỡ bài** với lý do. Bài biến mất khỏi trang chủ và kết quả tìm kiếm. URL chi tiết cũ trả HTTP 404.
3. Đăng xuất rồi mở lại `/admin/reviews`. Ứng dụng chuyển về trang đăng nhập. Tài khoản phóng viên truy cập URL admin sẽ nhận HTTP 403.

4. Mở **Lịch sử** từ danh sách bài của phóng viên hoặc màn hình duyệt của quản trị. Với bài đã trả hoặc gỡ, quản trị mở **Bài cần sửa** rồi chọn tiêu đề. Mỗi lần gửi, gửi lại, duyệt, trả hoặc gỡ bài thành công thêm một dòng gồm người thao tác, thời điểm, trạng thái trước và sau. Dòng trả và gỡ giữ cả lý do. Trong hai bản demo kiểm thử, MySQL và Tomcat cùng dùng UTC. Bài cũ có thể có lịch sử trống. Nếu tác giả xóa một bài ở trạng thái cho phép, các sự kiện của bài cũng được xóa.

## Kiểm thử

`mvn test` chạy các kiểm thử không cần MySQL. Để kiểm tra giao dịch và phân quyền, dùng một MySQL riêng đã nạp schema và seed mới, đặt `NEWS_DB_URL`, `NEWS_DB_USER` và `NEWS_DB_PASSWORD` trỏ tới DB thử nghiệm, rồi chạy lệnh sau.

```sh
NEWS_REPORTER_IT=true NEWS_SEED_IT=true mvn clean verify
```

Ngày 09/12/2026, bộ kiểm thử chạy trên MySQL 8.4.13 với cả DB mới và DB nâng cấp từ commit `49129ef`. Tomcat 10.1.62 chạy WAR dưới `/news`.

| Phép thử | Kết quả quan sát |
|---|---|
| Migration trên DB cũ, chạy hai lần | 4 tài khoản, 3 chuyên mục, 19 bài giữ nguyên từng trường. Bảng sự kiện rỗng, cùng DDL với bản cài mới. |
| Nhập bộ mẫu | DB trống nhận 24 bài, 0 sự kiện. DB đã nhập ấn bản trước cập nhật đúng 12 tin và thêm 6 tin. Cả hai demo đang chạy có cùng kết quả nâng cấp. Lượt nhập thứ hai giữ nguyên tất cả các dòng. |
| Bảo vệ thay đổi của người dùng | DB thử có 10 tin bị sửa theo các cách khác nhau và 1 ID mới đã có người dùng. Seed giữ nguyên 11 dòng này và 6 bài nghiệp vụ, chỉ cập nhật 2 tin còn nguyên và thêm 5 tin. Lịch sử và tài khoản được đối chiếu từng trường. |
| Ảnh và nguồn | 18/18 URL nguồn chính trả HTTP 200. Bốn JPEG và một PNG trả HTTP 200 ở `/news/assets/news/`, giải mã được và khớp từng byte với tệp trong ứng dụng. URL ảnh HTTPS bên ngoài giữ nguyên ở trang xem trước và trang công khai. |
| Gửi → trả → gửi lại → duyệt → gỡ | 5 sự kiện đúng thứ tự, người thao tác lấy từ phiên dù POST truyền ID khác. Khách đọc được bài sau khi duyệt (200), sau khi gỡ nhận 404. |
| Quyền đọc lịch sử | Khách được chuyển tới đăng nhập (302), sai vai trò nhận 403, phóng viên khác nhận 404, tác giả và quản trị nhận 200. |
| Gửi/duyệt lặp, thiếu lý do, thiếu CSRF | Lần lặp trả 409, thiếu lý do trả 400, thiếu CSRF trả 403. Hai phiên admin duyệt đồng thời trả 302 và 409, chỉ một sự kiện duyệt được ghi. |
| Lỗi ghi lịch sử trên MySQL | Thu quyền INSERT trong DB kiểm thử làm gửi bài trả 500. Bài vẫn là DRAFT, có 0 sự kiện. Cấp lại quyền và gửi thành công tạo đúng 1 dòng. Lỗi khóa ngoại phía duyệt hoàn tác cả trạng thái và thời điểm đăng. |
| `NEWS_REPORTER_IT=true NEWS_SEED_IT=true mvn clean verify` | 34 ca đạt trên mỗi bản DB, gồm 6 ca dùng MySQL. Không có lỗi hay ca bỏ qua. WAR đóng gói thành công. |

### Tiếng Việt và màn hình hẹp

Firefox 162 trên Linux được kiểm tra ở 1280, 375 và 320 px trên 10 màn hình công khai, phóng viên và quản trị. Cả 30 lượt đo có `scrollWidth` bằng chiều rộng viewport. Thêm 12 lượt thử với tiêu đề, nhãn chuyên mục hoặc URL dài trên hai cỡ hẹp đều đạt. Ảnh và trường nhập co theo vùng chứa. [Ảnh chụp ba màn hình](docs/kiem-tra-responsive.png) · [Số đo theo trang và kích thước](docs/kiem-tra-trinh-duyet.json)

Masthead và footer đã hiển thị đúng trước khi sửa nhờ cấu hình nhóm JSP trong `web.xml`. Hai file include hiện cũng khai báo `pageEncoding="UTF-8"`. Tomcat trả HTML UTF-8, Java 17 dùng UTF-8 và MySQL lưu dữ liệu bằng `utf8mb4`. Georgia cài trên máy kiểm thử chỉ có 54/146 ký tự trong bộ nguyên âm có dấu và Đ/đ. Giao diện ưu tiên Liberation Serif cho tiêu đề và thân bài báo. Liberation Serif và Liberation Sans đều có đủ 146/146 ký tự. Đã đối chiếu dấu từ DB đến DOM và ảnh chụp. Giới hạn 300 đơn vị chỉ dùng khi kiểm tra bộ tin mẫu công khai. Phóng viên vẫn có thể lưu bản nháp ngắn.

Hai demo kiểm chứng trên máy phát triển dùng các cổng cục bộ riêng. [Bản khởi tạo mới](http://127.0.0.1:32770/news/) · [Bản nâng cấp](http://127.0.0.1:32771/news/) · [Báo cáo Word](docs/Baocao_Bao_dien_tu.docx)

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
