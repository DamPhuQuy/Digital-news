# Báo điện tử

Khách có thể đọc báo, tìm theo tiêu đề và lọc chuyên mục mà không cần tài khoản. Phóng viên có thể soạn, sửa và gửi bài để duyệt. Quản trị viên đăng nhập để quản lý chuyên mục, xem trước, duyệt, trả và gỡ bài.

## Chạy trên Tomcat

Dùng JDK 17, Maven 3.9+, Tomcat 10.1 và MySQL 8.0.19 trở lên (script SQL dùng cú pháp VALUES ROW). Tomcat 9 không chạy được WAR này vì dùng namespace `javax.servlet`.

Nếu dùng MySQL84 ở cổng `3307`, thêm `--host=127.0.0.1 --port=3307` khi gọi `mysql` và đặt `NEWS_DB_URL=jdbc:mysql://127.0.0.1:3307/news_db` trong `.env`.

1. Từ thư mục dự án, nhập file SQL vào **MySQL cục bộ chưa có bảng của ứng dụng**. Script tạo database `news_db`, 4 bảng dữ liệu và nạp sẵn dữ liệu mẫu.

   ```sh
   mysql --default-character-set=utf8mb4 -u root -p < sql/news_db.sql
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

Mở [trang đăng nhập](http://localhost:8080/news/login). Các mật khẩu dưới đây khớp với hash BCrypt trong `sql/news_db.sql` và chỉ dùng cho cơ sở dữ liệu demo cục bộ.

| Email | Mật khẩu demo | Vai trò |
|---|---|---|
| `demo.admin@news.test` | `NewsAdmin2026!` | ADMIN |
| `demo.reporter1@news.test` | `NewsReporter1!` | REPORTER |
| `demo.reporter2@news.test` | `NewsReporter2!` | REPORTER |

1. Đăng nhập bằng tài khoản admin. Ở **Chờ duyệt**, mở một bài để xem toàn văn. Thử **Trả bài** với lý do ở một bài và **Duyệt và đăng** ở bài còn lại.
2. Mở **Bài đã đăng**, xem lại bài vừa duyệt rồi **Gỡ bài** với lý do. Bài biến mất khỏi trang chủ và kết quả tìm kiếm. URL chi tiết cũ trả HTTP 404.
3. Đăng xuất rồi mở lại `/admin/reviews`. Ứng dụng chuyển về trang đăng nhập. Tài khoản phóng viên truy cập URL admin sẽ nhận HTTP 403.

4. Mở **Lịch sử** từ danh sách bài của phóng viên hoặc màn hình duyệt của quản trị. Với bài đã trả hoặc gỡ, quản trị mở **Bài cần sửa** rồi chọn tiêu đề. Mỗi lần gửi, gửi lại, duyệt, trả hoặc gỡ bài thành công thêm một dòng gồm người thao tác, thời điểm, trạng thái trước và sau. Dòng trả và gỡ giữ cả lý do. Trong hai bản demo kiểm thử, MySQL và Tomcat cùng dùng UTC. Bài cũ có thể có lịch sử trống. Nếu tác giả xóa một bài ở trạng thái cho phép, các sự kiện của bài cũng được xóa.

## Kiểm tra chạy thử và hiển thị

Đóng gói lại `target/news.war` bằng `mvn clean package`, triển khai lên Tomcat và chạy qua các bước ở mục **Tài khoản demo và kiểm tra duyệt bài** để kiểm chứng các luồng đọc tin, đăng nhập, soạn bài, duyệt bài, trả bài, gỡ bài và xem lịch sử.

Firefox 162 trên Linux được kiểm tra ở 1280, 375 và 320 px trên 10 màn hình công khai, phóng viên và quản trị. Cả 30 lượt đo có `scrollWidth` bằng chiều rộng viewport. Thêm 12 lượt thử với tiêu đề, nhãn chuyên mục hoặc URL dài trên hai cỡ hẹp đều đạt. Ảnh và trường nhập co theo vùng chứa. [Ảnh chụp ba màn hình](docs/kiem-tra-responsive.png) · [Số đo theo trang và kích thước](docs/kiem-tra-trinh-duyet.json)

Masthead và footer đã hiển thị đúng trước khi sửa nhờ cấu hình nhóm JSP trong `web.xml`. Hai file include hiện cũng khai báo `pageEncoding="UTF-8"`. Tomcat trả HTML UTF-8, Java 17 dùng UTF-8 và MySQL lưu dữ liệu bằng `utf8mb4`. Georgia cài trên máy kiểm thử chỉ có 54/146 ký tự trong bộ nguyên âm có dấu và Đ/đ. Giao diện ưu tiên Liberation Serif cho tiêu đề và thân bài báo. Liberation Serif và Liberation Sans đều có đủ 146/146 ký tự. Đã đối chiếu dấu từ DB đến DOM và ảnh chụp. Giới hạn 300 đơn vị chỉ dùng khi kiểm tra bộ tin mẫu công khai. Phóng viên vẫn có thể lưu bản nháp ngắn.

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
