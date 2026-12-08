# Báo điện tử bằng JSP và Servlet

**Mục tiêu demo** · Phóng viên viết bài, quản trị viên đọc và duyệt, độc giả tìm được bài vừa đăng. Nếu bài cần sửa, quản trị viên trả bài kèm lý do và phóng viên gửi lại.

## 1. Phân công

| Thành viên | Phụ trách chính | Phần dùng chung cần bàn giao sớm |
|---|---|---|
| TV1 | Trang đọc báo, tìm kiếm, phân trang, quản lý chuyên mục | Khung Maven, kết nối JDBC, giao diện chung, hướng dẫn chạy |
| TV2 | Khu vực phóng viên, soạn và gửi bài | Schema, dữ liệu mẫu, Article và ArticleStatus |
| TV3 | Đăng nhập, phân quyền, duyệt bài | User, session, bộ lọc quyền |

TV1 làm màn hình quản lý chuyên mục vì menu và bộ lọc đều dùng dữ liệu này. TV3 bảo vệ các đường dẫn nội bộ và cung cấp cách kiểm tra token CSRF chung cho các form.

Mỗi người viết Servlet, BO, DAO và JSP cho phần mình. Mỗi đầu việc có mã bên dưới có thể giao thành một issue. Hoàn thành khi người khác chạy được và kiểm tra được kết quả mô tả trong ô.

### TV1 · Đọc báo và chuyên mục

- [x] **A1 — Khởi tạo ứng dụng.** Tạo Maven WAR, cấu hình Servlet, JSTL, MySQL Connector/J, UTF-8, DBConnection.getConnection() và trang mặc định /home. Ghi cách chạy Tomcat, nhập SQL, đặt thông tin DB trong README. Kiểm tra bằng một truy vấn đơn giản.
- [x] **A2 — Chuyên mục dùng chung.** Viết Category, CategoryDAO, CategoryBO. Bàn giao CategoryBO.findAll() trả List<Category> cho TV2. Làm header, footer, CSS và menu chuyên mục. Dùng context path cho link và form.
- [x] **A3 — Trang chủ.** Hiển thị ảnh nếu có, tiêu đề, tóm tắt và ngày đăng. Chỉ lấy PUBLISHED, sắp xếp published_at DESC, id DESC. Có thể dùng bài đầu làm tin nổi bật mà không thêm cột dữ liệu.
- [x] **A4 — Lọc, tìm và phân trang.** Dùng lại trang chủ. Tìm theo tiêu đề, kết hợp chuyên mục, 10 bài/trang. Giữ q và categoryId khi chuyển trang. Hiển thị thông báo khi rỗng. Dùng cùng điều kiện cho truy vấn đếm và truy vấn lấy danh sách.
- [x] **A5 — Chi tiết bài.** JOIN lấy tên tác giả và chuyên mục. Hiển thị nội dung giữ xuống dòng. Trả 404 khi bài không tồn tại hoặc chưa xuất bản, kể cả khi nhập trực tiếp ID.
- [x] **A6 — Quản lý chuyên mục.** Admin thêm, đổi tên và xóa chuyên mục trống trên một trang. Báo lỗi nếu tên trống, trùng hoặc chuyên mục còn bài. Không xóa dây chuyền bài báo.

**File chính** · HomeServlet, ArticleDetailServlet, CategoryServlet, PublicArticleBO/DAO, CategoryBO/DAO, Category.java, public/home.jsp, public/detail.jsp, admin/categories.jsp, common/header.jsp, common/footer.jsp, assets/style.css.

### TV2 · Phóng viên và dữ liệu

- [x] **B1 — Dữ liệu mẫu.** Viết schema.sql, seed.sql, Article.java và ArticleStatus.java. Phối hợp TV3 để tạo mật khẩu mẫu đúng định dạng hash. Chuẩn bị 1 admin, 2 phóng viên, 3 chuyên mục, ít nhất 12 bài đã đăng và mẫu ở mỗi trạng thái còn lại.
- [x] **B2 — Bài của tôi.** Liệt kê bài theo ID người đăng nhập. Hiện trạng thái, lý do trả bài và thao tác hợp lệ. Đảm bảo hai phóng viên nhìn thấy danh sách riêng.
- [x] **B3 — Soạn bài.** Dùng một form cho cả tạo và sửa. Nhập tiêu đề, chuyên mục, tóm tắt, URL ảnh tùy chọn và nội dung văn bản. Kiểm tra trường bắt buộc và độ dài trong BO. Khi lỗi, giữ dữ liệu đã nhập. Bài mới luôn là DRAFT.
- [x] **B4 — Sửa và xóa.** Chỉ cho tác giả thao tác với DRAFT hoặc REJECTED. Sửa bài bị trả vẫn giữ lý do đến lúc gửi lại. Xác nhận trước khi xóa. Thử đổi ID trên URL và trong form sang bài của người khác.
- [x] **B5 — Gửi duyệt.** Cho gửi DRAFT hoặc REJECTED hợp lệ sang PENDING, xóa lý do cũ. Sau khi gửi, khóa sửa và xóa. Thử gửi hai lần và kiểm tra lần sau không làm thay đổi dữ liệu.

**File chính** · ReporterArticleServlet, ReporterArticleBO, ReporterArticleDAO, Article.java, ArticleStatus.java, reporter/list.jsp, reporter/form.jsp, sql/schema.sql, sql/seed.sql.

### TV3 · Tài khoản và biên tập

- [x] **C1 — Đăng nhập và đăng xuất.** Viết User, UserDAO, AuthBO. Tìm tài khoản theo email, kiểm tra mật khẩu bằng thư viện BCrypt. Thống nhất hash mẫu với TV2. Đổi session ID khi đăng nhập thành công, lưu currentUser gồm id, displayName, role. Đăng xuất hủy session.
- [x] **C2 — Phân quyền.** AuthFilter bảo vệ /reporter/* và /admin/*. Chưa đăng nhập thì chuyển về /login, sai vai trò trả 403. Sau đăng nhập chuyển tới danh sách bài tương ứng. Kiểm tra cả GET lẫn POST. Bàn giao cách gắn token CSRF vào form và kiểm tra token khi nhận POST.
- [x] **C3 — Danh sách duyệt.** Mặc định liệt kê PENDING, cho chuyển sang danh sách PUBLISHED để gỡ bài. Hiện tiêu đề, tác giả và chuyên mục.
- [x] **C4 — Xem trước và duyệt.** Cho admin đọc toàn bài trước khi quyết định. Duyệt PENDING thành PUBLISHED và ghi published_at. Trả PENDING thành REJECTED phải có lý do. Kiểm tra phóng viên đọc được lý do.
- [x] **C5 — Gỡ bài.** Chuyển PUBLISHED về REJECTED, yêu cầu lý do và đặt published_at về NULL. Kiểm tra bài biến mất khỏi trang chủ, tìm kiếm và URL chi tiết. Khi duyệt lại, ghi thời điểm đăng mới.

TV3 đã kiểm tra lý do trả và gỡ bài được lưu trong `articles.rejection_reason`. Đã kiểm tra qua HTTP trên bản tích hợp. Phóng viên thấy lý do, sửa bài và gửi lại được.

**File chính** · LoginServlet, LogoutServlet, AuthFilter, ReviewServlet, AuthBO, UserDAO, ReviewBO, ReviewDAO, User.java, auth/login.jsp, admin/reviews.jsp, admin/preview.jsp.

## 2. Cấu trúc và quy ước MVC

Giả định nhóm dùng JDK 17, Tomcat 10.1, jakarta.servlet, Maven, MySQL 8, JDBC, JSP, JSTL và CSS cơ bản. Nếu phòng máy dùng Tomcat 9, thống nhất lại namespace javax.servlet và dependency tương ứng trước khi chia nhánh.

```text
pom.xml
README.md
sql/
    schema.sql
    seed.sql
src/main/java/vn/news/
    controller/        Các Servlet
    filter/            AuthFilter
    model/
        bean/          User, Category, Article, ArticleStatus
        bo/            Quy tắc nghiệp vụ
        dao/           SQL và ánh xạ ResultSet
    util/              DBConnection
src/main/webapp/
    assets/
    WEB-INF/
        views/
            common/
            public/
            auth/
            reporter/
            admin/
```

Ví dụ khi mở /article?id=15, ArticleDetailServlet đọc id rồi gọi PublicArticleBO.findPublishedById(15). DAO tìm bài có đúng ID và trạng thái PUBLISHED. Nếu tìm thấy, Servlet đặt request attribute article và forward tới /WEB-INF/views/public/detail.jsp. JSP dùng EL và JSTL để hiển thị.

- Bean dùng trường private, getter/setter. Article có thể thêm authorName và categoryName để hiện kết quả JOIN. Không cần thêm DTO cho từng trang.
- BO kiểm tra nghiệp vụ. DAO dùng PreparedStatement và try-with-resources. Không giữ Connection, User hay dữ liệu từng request trong biến instance của Servlet.
- GET đọc dữ liệu. POST thay đổi dữ liệu. Thành công thì redirect, lỗi nhập liệu thì forward lại form kèm error. Kiểm tra CSRF cho form thay đổi dữ liệu.
- JSP đặt dưới WEB-INF, xuất văn bản bằng c:out. Dùng CSS white-space: pre-wrap cho nội dung. Chỉ nhận URL ảnh HTTP(S) hợp lệ. Tránh Java scriptlet và SQL trong JSP.
- Tách ba nhóm truy vấn bài viết theo người phụ trách để giảm xung đột Git. Mỗi BO/DAO là một class cụ thể. Có thể dùng một Servlet cho các thao tác liên quan bằng nhiều URL mapping và getServletPath().

## 3. Dữ liệu và quy tắc dùng chung

Gợi ý cho schema mới. Nếu nhóm đã có SQL, giữ các cột đang dùng và đối chiếu tên với bảng này trước khi viết DAO.

| Bảng | Cột cần dùng |
|---|---|
| users | id BIGINT PK, display_name VARCHAR(120), email VARCHAR(254) UNIQUE, password_hash VARCHAR(255), role VARCHAR(20) |
| categories | id BIGINT PK, name VARCHAR(100) UNIQUE |
| articles | id BIGINT PK, author_id FK, category_id FK, title VARCHAR(255), summary VARCHAR(500), content TEXT, image_url VARCHAR(2048), status VARCHAR(20), rejection_reason VARCHAR(500), created_at DATETIME, published_at DATETIME |

ID tự tăng. Dùng utf8mb4. Các cột bắt buộc, ngoại trừ image_url, rejection_reason và published_at. summary có thể dùng chuỗi rỗng. created_at mặc định thời điểm tạo. status mặc định DRAFT. author_id tham chiếu users.id, category_id tham chiếu categories.id. Dùng ON DELETE RESTRICT cho cả hai. Độc giả truy cập công khai. Chỉ REPORTER và ADMIN cần tài khoản.

| Người thực hiện | Thao tác | Trước | Sau |
|---|---|---|---|
| Phóng viên | Tạo | Chưa có | DRAFT |
| Tác giả | Sửa hoặc xóa | DRAFT, REJECTED | Giữ trạng thái hoặc xóa |
| Tác giả | Gửi duyệt | DRAFT, REJECTED | PENDING |
| Admin | Duyệt | PENDING | PUBLISHED |
| Admin | Trả hoặc gỡ kèm lý do | PENDING, PUBLISHED tương ứng | REJECTED |

Bài bị gỡ dùng lại trạng thái REJECTED để phóng viên chỉnh sửa và gửi lại. Bản cơ bản không lưu lịch sử phiên bản.

Ví dụ DAO gửi duyệt. Lấy author_id từ session. Nếu số dòng cập nhật bằng 0, báo thao tác không còn hợp lệ. Áp dụng cùng nguyên tắc khi sửa, xóa, duyệt và gỡ.

```sql
UPDATE articles
SET status = 'PENDING', rejection_reason = NULL
WHERE id = ? AND author_id = ? AND status IN ('DRAFT', 'REJECTED');
```

## 4. URL thống nhất

Các URL dưới đây tính từ context path của ứng dụng. Dùng cùng tên tham số trong JSP và Servlet.

| Chủ trì | Method và URL | Dữ liệu, kết quả |
|---|---|---|
| TV1 | GET /home | q, categoryId, page tùy chọn. Trả articles, categories, page, totalPages |
| TV1 | GET /article?id= | article |
| TV1 | GET /admin/categories | categories |
| TV1 | POST /admin/categories/save | name, có id thì đổi tên |
| TV1 | POST /admin/categories/delete | id |
| TV2 | GET /reporter/articles | articles của currentUser |
| TV2 | GET /reporter/form | categories, có id thì nạp thêm article |
| TV2 | POST /reporter/save | id tùy chọn, title, summary, categoryId, content, imageUrl |
| TV2 | POST /reporter/delete, /reporter/submit | id |
| TV3 | GET /login, POST /login | Hiện form, nhận email và password |
| TV3 | POST /logout | Hủy session, về /home |
| TV3 | GET /admin/reviews | status tùy chọn, trả articles |
| TV3 | GET /admin/preview?id= | article |
| TV3 | POST /admin/publish | id |
| TV3 | POST /admin/reject, /admin/unpublish | id, reason |

## 5. Thứ tự tích hợp đề xuất

| Mốc | TV1 | TV2 | TV3 | Điều kiện qua mốc |
|---|---|---|---|---|
| Buổi 1 | A1, A2 | B1 | C1, C2 | Cả ba chạy cùng DB, đăng nhập được, có danh sách chuyên mục |
| Buổi 2 | A3, A5 | B2, B3, B5 | C3, C4 | Tạo một bài mới, gửi, duyệt và đọc được trên trang chủ |
| Buổi 3 | A4, A6 | B4, kiểm tra quyền sở hữu | C5, kiểm tra quyền theo URL | Hoàn thành luồng trả bài, gỡ bài, tìm kiếm và quản lý chuyên mục |
| Buổi 4 | Kiểm thử chéo và README | Kiểm thử chéo và dữ liệu demo | Kiểm thử chéo và sửa lỗi tích hợp | Một thành viên dựng lại từ đầu theo README và demo trọn luồng |

Buổi đầu chốt tên trường, API dùng chung và merge phần khung sớm. TV1 giữ pom.xml và CSS chung. TV2 giữ schema và Article. TV3 gửi dependency BCrypt cho TV1. Sau đó mỗi người dùng một nhánh riêng, ghép sau từng mốc. Nếu thiếu thời gian, cắt gỡ bài và phân trang trước, giữ luồng viết, duyệt, đọc và kiểm tra quyền.

## 6. Checklist nghiệm thu chung

- [x] Khách xem được tin mới, lọc và tìm tiếng Việt. Chuyển trang vẫn giữ bộ lọc.
- [x] Phóng viên A tạo nháp và gửi. Khách không xem được qua ID. Phóng viên B không sửa, xóa hoặc gửi được bài của A.
- [x] Admin trả bài. A nhìn thấy lý do, sửa và gửi lại. Admin duyệt. Bài xuất hiện đúng chuyên mục, có tên tác giả và thời gian đăng.
- [x] Admin gỡ bài. Link cũ trả 404. A sửa và gửi lại được.
- [x] Không xóa được chuyên mục có bài. Đổi tên chuyên mục được phản ánh ở trang đọc và form soạn bài.
- [x] Đăng xuất rồi mở URL nội bộ phải đăng nhập lại. Phóng viên gửi POST duyệt bài bị từ chối.
- [x] Tiêu đề chứa ký tự HTML hiển thị như văn bản. Refresh sau khi lưu không tạo bài trùng.
- [x] README có phiên bản môi trường, cách tạo DB, cấu hình kết nối, URL mở ứng dụng và tài khoản mẫu chỉ dùng cục bộ.

**Để sau khi hoàn thành** · Đăng ký độc giả, bình luận, tag, lượt xem, bài liên quan, upload ảnh, rich text editor, dashboard và quản lý tài khoản qua giao diện. Nhóm có thể chọn thêm một chức năng nếu đề bài yêu cầu.
