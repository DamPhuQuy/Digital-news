# FlashEnglish - Website Học Tiếng Anh Qua Flashcard (JSP/Servlet MVC)

> **Đề tài bài tập nhóm môn Lập trình Web**  
> **Giảng viên hướng dẫn:** Thầy Mai Văn Hà — Khoa Công nghệ Thông tin

---

## 🌟 Giới thiệu tổng quan
**FlashEnglish** là nền tảng học từ vựng tiếng Anh trực tuyến dựa trên phương pháp **Flashcard** và nguyên lý **Lặp lại ngắt quãng (Spaced Repetition)**. Ứng dụng được xây dựng theo chuẩn mô hình kiến trúc **MVC (Model - View - Controller)** sử dụng công nghệ cốt lõi **Java Servlet, JSP, JSTL, JDBC và cơ sở dữ liệu MySQL**.

### ✨ Đặc điểm nổi bật
- **Mã nguồn mẫu mực, dễ đọc, dễ hiểu:** Cấu trúc phân lớp rõ ràng, tên biến/hàm tường minh, chú thích tiếng Việt chi tiết, phục vụ tối ưu cho việc bảo vệ bài tập nhóm.
- **Giao diện Clean & Hiện đại (No-slop CSS):** Không lạm dụng hiệu ứng thừa hay CSS rườm rà. Thiết kế tập trung vào sự tinh tế, khả năng đọc và trải nghiệm học tập tốt nhất.
- **Thẻ Flashcard 3D tương tác:** Lật thẻ mượt mà, hỗ trợ thao tác chuột và toàn bộ phím tắt bàn phím (`Space`, `←`, `→`, `1`, `2`, `3`, `S`).
- **Phát âm tiếng Anh bản xứ:** Tích hợp trực tiếp Web Speech API cho âm thanh chuẩn xác, không phụ thuộc dịch vụ ngoài tốn phí.
- **Kiểm tra trắc nghiệm 4 đáp án:** Tự động sinh câu hỏi trắc nghiệm kèm đáp án gây nhiễu, chấm điểm và xem lại lời giải chi tiết.
- **Linh hoạt kết nối CSDL:** Hỗ trợ kết nối MySQL chính thức (port 3306/3307) kèm cơ chế tự động kích hoạt CSDL H2 In-Memory dự phòng khi máy chấm chưa cài sẵn MySQL.

---

## 📦 Thành phần bàn giao theo yêu cầu
Theo đúng hướng dẫn của Thầy Mai Văn Hà, bộ sản phẩm nộp gồm đầy đủ 3 phần:
1. **Source code:** Toàn bộ mã nguồn Java Web MVC chuẩn Maven, sẵn sàng chạy ngay.
2. **Cơ sở dữ liệu:** File [`database.sql`](database.sql) chứa DDL tạo bảng và dữ liệu mẫu phong phú (TOEIC, IELTS, IT, Giao tiếp).
3. **Báo cáo đồ án:** File [`Baocao.docx`](Baocao.docx) và [`Baocao.md`](Baocao.md) đầy đủ cấu trúc:
   - Mở đầu
   - Chương 1: Giới thiệu tổng quan đề tài
   - Chương 2: Phân tích và thiết kế của hệ thống chương trình (Use Cases, ERD, Kiến trúc MVC, Class & Sequence Diagram, Giao diện)
   - Chương 3: Cài đặt và triển khai (Công nghệ, Cấu trúc MVC, Hướng dẫn chạy, Minh họa chức năng)
   - Kết luận
   - Công việc của các thành viên trong nhóm (Bảng phân công nhiệm vụ và tỷ lệ hoàn thành)

---

## 🛠️ Công nghệ sử dụng
- **Backend:** Java 17/21/25, Java Servlet API 4.0, JavaServer Pages (JSP) 2.3, JSTL 1.2
- **Database:** MySQL 8.0, JDBC PreparedStatement, Driver `mysql-connector-j` 8.3.0
- **Security:** Mã hóa mật khẩu một chiều SHA-256 (`PasswordUtil`), Bộ lọc phân quyền (`AuthFilter`), Bộ lọc mã hóa UTF-8 (`EncodingFilter`)
- **Frontend:** HTML5 ngữ nghĩa, CSS3 Custom Properties (Design Tokens), Vanilla JavaScript ES6+, Web Speech API (Text-to-Speech)
- **Build tool & Server:** Apache Maven, Tích hợp Embedded Tomcat 9.0.86 (chạy 1-click không cần cài server rời) hoặc xuất file `.war` triển khai lên Tomcat độc lập.

---

## 🚀 Hướng dẫn cài đặt và chạy ứng dụng

### Yêu cầu môi trường
- Đã cài đặt **Java (JDK 17 trở lên)**
- Đã cài đặt **Apache Maven (3.8 trở lên)**
- *(Tùy chọn)* MySQL Server 8.0 nếu muốn lưu trữ dữ liệu bền vững (nếu không có, hệ thống sẽ tự động dùng H2 Database dự phòng).

---

### Cách 1: Khởi chạy siêu tốc bằng Maven (Khuyên dùng khi chạy thử & chấm bài)
Chỉ cần mở Terminal tại thư mục dự án và chạy câu lệnh:

```bash
mvn compile exec:java
```

Mở trình duyệt Web và truy cập:
👉 **[http://localhost:8088/](http://localhost:8088/)**

---

### Cách 2: Chạy với Cơ sở dữ liệu MySQL

1. **Khởi tạo cơ sở dữ liệu:**
   - Mở MySQL Workbench, phpMyAdmin hoặc chạy lệnh MySQL:
     ```bash
     mysql -u root -p < database.sql
     ```
   - Lệnh trên sẽ tự động tạo cơ sở dữ liệu `flashcard_db` cùng các bảng và nạp 30 từ vựng mẫu thuộc 5 bộ thẻ.

2. **Cấu hình thông tin kết nối (nếu cần):**
   - Mở file `src/main/resources/db.properties` để điều chỉnh thông số tương ứng với máy của bạn:
     ```properties
     db.host=localhost
     db.port=3306        # hoặc 3307 nếu chạy qua Docker
     db.name=flashcard_db
     db.user=root
     db.password=root    # mật khẩu MySQL của bạn (để trống nếu dùng XAMPP)
     ```

3. **Khởi chạy ứng dụng:**
   ```bash
   mvn compile exec:java
   ```

---

### Cách 3: Đóng gói file `.war` và triển khai lên Tomcat độc lập (Eclipse / NetBeans / IntelliJ)
1. Đóng gói project thành file WAR:
   ```bash
   mvn clean package -DskipTests
   ```
2. File WAR sẽ được tạo tại: `target/flashcard-english.war`.
3. Copy file `flashcard-english.war` vào thư mục `webapps/` của máy chủ Apache Tomcat (8.5, 9.0 hoặc 10.1 kèm converter).
4. Khởi động Tomcat và truy cập: `http://localhost:8080/flashcard-english/`.

---

## 🔑 Tài khoản thử nghiệm có sẵn trong CSDL

| Loại tài khoản | Tên đăng nhập | Mật khẩu | Quyền hạn |
| :--- | :--- | :--- | :--- |
| **Học viên (Learner)** | `student` | `123456` | Học thẻ, làm trắc nghiệm, theo dõi tiến độ, tạo bộ thẻ cá nhân |
| **Quản trị (Admin)** | `admin` | `admin123` | Quản lý toàn bộ danh mục, bộ thẻ, từ vựng và tài khoản |

*(Bạn cũng có thể tự đăng ký một tài khoản mới bất kỳ qua trang Đăng ký).*

---

## 📂 Cấu trúc thư mục mã nguồn chuẩn MVC

```
Flash-Card-English/
├── pom.xml                                   # Cấu hình Maven & dependencies
├── database.sql                              # Kịch bản CSDL & dữ liệu mẫu
├── Baocao.docx                               # Báo cáo Word nộp bài tập nhóm
├── Baocao.md                                 # Bản thảo báo cáo Markdown chi tiết
├── README.md                                 # Hướng dẫn dự án
└── src/
    └── main/
        ├── java/com/flashcard/
        │   ├── Main.java                     # Lớp chạy Embedded Tomcat trực tiếp
        │   ├── model/                        # Các Entity POJO (Model)
        │   │   ├── User.java
        │   │   ├── Category.java
        │   │   ├── Deck.java
        │   │   ├── Flashcard.java
        │   │   ├── StudyProgress.java
        │   │   ├── QuizQuestion.java
        │   │   └── QuizResult.java
        │   ├── dao/                          # Data Access Objects (JDBC)
        │   │   ├── DBContext.java            # Kết nối JDBC & fallback tự động
        │   │   ├── UserDAO.java
        │   │   ├── CategoryDAO.java
        │   │   ├── DeckDAO.java
        │   │   ├── FlashcardDAO.java
        │   │   ├── StudyProgressDAO.java
        │   │   └── QuizResultDAO.java
        │   ├── controller/                   # Các Servlet điều khiển (Controller)
        │   │   ├── HomeServlet.java          # Trang chủ
        │   │   ├── AuthServlet.java          # Đăng nhập / Đăng ký / Đăng xuất
        │   │   ├── DeckServlet.java          # Danh sách & tìm kiếm bộ thẻ
        │   │   ├── DeckDetailServlet.java    # Chi tiết bộ thẻ
        │   │   ├── DeckManageServlet.java    # Thêm / Sửa / Xóa bộ thẻ
        │   │   ├── FlashcardManageServlet.java# Thêm / Sửa / Xóa từ vựng
        │   │   ├── StudyServlet.java         # Phiên học Flashcard 3D & AJAX
        │   │   ├── QuizServlet.java          # Trắc nghiệm 4 lựa chọn & chấm điểm
        │   │   └── ProfileServlet.java       # Hồ sơ cá nhân & tiến độ học
        │   ├── filter/                       # Filters tiền xử lý
        │   │   ├── EncodingFilter.java       # Ép bảng mã UTF-8 tiếng Việt
        │   │   └── AuthFilter.java           # Kiểm soát bảo mật URL
        │   └── util/
        │       └── PasswordUtil.java         # Băm mật khẩu SHA-256 an toàn
        ├── resources/
        │   ├── db.properties                 # File cấu hình kết nối CSDL
        │   └── database.sql                  # Bản sao script dữ liệu dự phòng
        └── webapp/
            ├── WEB-INF/
            │   ├── web.xml                   # Cấu hình Deployment Descriptor
            │   └── views/                    # Tầng giao diện JSP (View)
            │       ├── common/               # Header, Footer, Navbar
            │       ├── home/index.jsp        # Trang chủ
            │       ├── auth/                 # login.jsp, register.jsp
            │       ├── deck/                 # list.jsp, detail.jsp, form.jsp
            │       ├── study/                # flashcard.jsp, quiz.jsp, quiz-result.jsp
            │       ├── manage/               # card-form.jsp
            │       └── profile/              # profile.jsp
            └── static/
                ├── css/style.css             # Clean CSS (No-slop design)
                └── js/study.js               # Lật thẻ 3D, Web Speech API & phím tắt
```

---

## ⌨️ Phím tắt khi học Flashcard
- <kbd>Space</kbd>: Lật qua lại giữa mặt trước và mặt sau thẻ.
- <kbd>&rarr;</kbd>: Chuyển sang từ tiếp theo.
- <kbd>&larr;</kbd>: Quay lại từ trước đó.
- <kbd>1</kbd>: Đánh giá mức độ **"Chưa nhớ" (Khó)**.
- <kbd>2</kbd>: Đánh giá mức độ **"Đang nhớ" (Tạm ổn)**.
- <kbd>3</kbd>: Đánh giá mức độ **"Đã thuộc" (Dễ)**.
- <kbd>S</kbd>: Nghe lại phát âm tiếng Anh bản xứ.
