---
title: "BÁO CÁO BÀI TẬP NHÓM"
subtitle: "XÂY DỰNG WEBSITE HỌC TIẾNG ANH QUA FLASHCARD THEO MÔ HÌNH MVC (JSP/SERVLET)"
author: "NHÓM SINH VIÊN KHOA CÔNG NGHỆ THÔNG TIN"
date: "Học kỳ I - Năm học 2026-2027"
---

# BỘ GIÁO DỤC VÀ ĐÀO TẠO
## KHOA CÔNG NGHỆ THÔNG TIN

---

### BÁO CÁO BÀI TẬP NHÓM
### HỌC PHẦN: LẬP TRÌNH WEB (JSP/SERVLET)

**ĐỀ TÀI:**
# XÂY DỰNG WEBSITE HỌC TIẾNG ANH THÔNG QUA FLASHCARD THEO MÔ HÌNH MVC

- **Giảng viên hướng dẫn:** Thầy Mai Văn Hà
- **Khoa:** Công nghệ Thông tin
- **Công nghệ áp dụng:** Java Servlet, JSP, JSTL, JDBC, MySQL, Maven, CSS3 Clean Design, Web Speech API

---

# MỤC LỤC TỔNG QUAN

1. **MỞ ĐẦU**
   - 1.1. Lý do chọn đề tài
   - 1.2. Mục tiêu nghiên cứu và xây dựng hệ thống
   - 1.3. Đối tượng và phạm vi ứng dụng
2. **CHƯƠNG 1: GIỚI THIỆU TỔNG QUAN ĐỀ TÀI**
   - 1.1. Bối cảnh và sự cần thiết của việc học từ vựng tiếng Anh
   - 1.2. Phương pháp học từ vựng qua Flashcard và Spaced Repetition
   - 1.3. Khảo sát các giải pháp hiện nay (Quizlet, Anki, Memrise)
   - 1.4. Đề xuất giải pháp website FlashEnglish
3. **CHƯƠNG 2: PHÂN TÍCH VÀ THIẾT KẾ CỦA HỆ THỐNG CHƯƠNG TRÌNH**
   - 2.1. Yêu cầu nghiệp vụ và kỹ thuật của hệ thống
   - 2.2. Phân tích chức năng và Biểu đồ Use Case
   - 2.3. Đặc tả chi tiết các Use Case chính
   - 2.4. Thiết kế cơ sở dữ liệu (Database Design & ERD)
   - 2.5. Thiết kế kiến trúc phần mềm theo mô hình MVC
   - 2.6. Biểu đồ lớp (Class Diagram) và Biểu đồ tuần tự (Sequence Diagram)
   - 2.7. Thiết kế giao diện người dùng (UI/UX)
4. **CHƯƠNG 3: CÀI ĐẶT VÀ TRIỂN KHAI**
   - 3.1. Môi trường phát triển và công cụ sử dụng
   - 3.2. Cấu trúc tổ chức thư mục mã nguồn
   - 3.3. Hiện thực hóa các lớp thành phần (Model - DAO - Controller - View)
   - 3.4. Xử lý bộ lọc mã hóa tiếng Việt và kiểm soát xác thực
   - 3.5. Hướng dẫn cài đặt cơ sở dữ liệu và triển khai chương trình
   - 3.6. Kết quả thực nghiệm và minh họa các chức năng
5. **KẾT LUẬN**
   - 5.1. Kết quả đạt được của dự án
   - 5.2. Các mặt còn hạn chế
   - 5.3. Hướng phát triển trong tương lai
6. **CÔNG VIỆC CỦA CÁC THÀNH VIÊN TRONG NHÓM**
   - Bảng phân công chi tiết công việc và tỷ lệ hoàn thành

---

# MỞ ĐẦU

### 1.1. Lý do chọn đề tài
Trong thời kỳ hội nhập toàn cầu, tiếng Anh đã trở thành kỹ năng thiết yếu đối với sinh viên và người đi làm, đặc biệt trong khối ngành Công nghệ Thông tin. Một trong những rào cản lớn nhất khi học ngoại ngữ chính là việc ghi nhớ từ vựng. Người học thường nhanh chóng quên từ mới nếu chỉ học thuộc lòng thụ động theo danh sách dài.

Phương pháp Flashcard (thẻ ghi nhớ) kết hợp nguyên lý lặp lại ngắt quãng (Spaced Repetition) đã được khoa học chứng minh là phương pháp ghi nhớ hiệu quả, trực quan và lâu bền nhất. Nhằm giải quyết nhu cầu học từ vựng thực tế của sinh viên, nhóm đã lựa chọn đề tài: **"Xây dựng website học tiếng Anh thông qua Flashcard theo mô hình MVC sử dụng công nghệ JSP/Servlet"**.

Đề tài không chỉ đáp ứng trọn vẹn yêu cầu học thuật của học phần Lập trình Web do Thầy Mai Văn Hà giảng dạy, mà còn hướng tới việc xây dựng một sản phẩm hoàn thiện, có tính ứng dụng cao, mã nguồn được tổ chức mẫu mực, sạch đẹp, dễ bảo trì, dễ hiểu khi báo cáo bảo vệ và không lạm dụng các hiệu ứng thừa thãi (No-slop CSS).

### 1.2. Mục tiêu nghiên cứu và xây dựng hệ thống
- Nắm vững và áp dụng chuẩn mực mô hình kiến trúc MVC (Model - View - Controller) trong phát triển ứng dụng Java Web doanh nghiệp.
- Làm chủ công nghệ cốt lõi: Java Servlet 4.0, JavaServer Pages (JSP), JavaServer Pages Standard Tag Library (JSTL), JDBC (Java Database Connectivity) với MySQL.
- Hiện thực hóa trải nghiệm học Flashcard trực quan: Lật thẻ tương tác 3D mượt mà, tích hợp phát âm tiếng Anh chuẩn bản xứ qua trình duyệt (Web Speech API), tự động đánh giá độ khó và ghi nhận tiến độ ghi nhớ cá nhân.
- Xây dựng module kiểm tra trắc nghiệm từ vựng tự động với 4 phương án lựa chọn và thống kê kết quả trực quan.
- Cung cấp tính năng quản lý danh mục, bộ thẻ (Decks) và thẻ từ vựng (Flashcards) dành cho người dùng và quản trị viên.

### 1.3. Đối tượng và phạm vi nghiên cứu
- **Đối tượng nghiên cứu:** Các quy trình học từ vựng ngoại ngữ qua Flashcard, mô hình kiến trúc phân lớp phần mềm MVC, cơ chế xử lý Request/Response trong Java Servlet Container, thiết kế cơ sở dữ liệu quan hệ MySQL.
- **Phạm vi ứng dụng:** Hệ thống Web học tiếng Anh trực tuyến hỗ trợ người học trên cả máy tính để bàn, máy tính xách tay và thiết bị di động.

---

# CHƯƠNG 1: GIỚI THIỆU TỔNG QUAN ĐỀ TÀI

### 1.1. Bối cảnh và sự cần thiết của việc học từ vựng tiếng Anh
Từ vựng là nền tảng cốt lõi của mọi kỹ năng ngôn ngữ: Nghe, Nói, Đọc, Viết. Tuy nhiên, theo "Đường cong quên lãng" (The Forgetting Curve) của nhà tâm lý học Hermann Ebbinghaus, bộ não con người có xu hướng quên tới 70% lượng kiến thức mới tiếp nhận chỉ sau 24 giờ nếu không được ôn tập có hệ thống.

Sinh viên chuyên ngành CNTT thường xuyên tiếp xúc với tài liệu tiếng Anh kỹ thuật, các kỳ thi chuẩn hóa như TOEIC, IELTS, nhưng việc ghi chép sổ tay truyền thống tốn nhiều thời gian và không tạo được phản xạ lặp lại chủ động (Active Recall). Việc ứng dụng công nghệ thông tin để số hóa quá trình học tập qua website là một nhu cầu cấp thiết.

### 1.2. Phương pháp học từ vựng qua Flashcard và Spaced Repetition
- **Chủ động gợi nhớ (Active Recall):** Khi nhìn vào mặt trước của thẻ (từ vựng, phiên âm IPA, câu ví dụ), người học phải tự vận động trí não để nhớ lại nghĩa và ngữ cảnh sử dụng trước khi lật mặt sau để kiểm chứng. Quá trình này tạo ra các liên kết nơ-ron thần kinh mạnh mẽ hơn việc đọc nghĩa có sẵn.
- **Lặp lại ngắt quãng (Spaced Repetition):** Những từ khó (người học đánh giá "Chưa nhớ") sẽ được ưu tiên xuất hiện lại với tần suất dày hơn; trong khi những từ đã thuộc sẽ được dãn cách thời gian ôn tập dài hơn, giúp tiết kiệm tối đa thời gian học tập.
- **Đa giác quan (Multisensory Learning):** Kết hợp hình ảnh trực quan, ký hiệu loại từ, phiên âm quốc tế IPA và âm thanh phát âm bản xứ giúp người học ghi nhớ toàn diện cả cách đọc, cách viết và ngữ cảnh.

### 1.3. Khảo sát các giải pháp hiện nay
| Tiêu chí so sánh | Quizlet | Anki | FlashEnglish (Đề tài đề xuất) |
| :--- | :--- | :--- | :--- |
| **Nền tảng** | Web / Mobile (Thương mại) | Desktop / Mobile (Mã nguồn mở) | Web đa nền tảng (JSP/Servlet MVC) |
| **Giao diện** | Nhiều quảng cáo ở bản miễn phí | Giao diện cũ, phức tạp với người mới | Tinh giản, hiện đại, không rối mắt (No-slop) |
| **Phát âm từ** | Cần tài khoản trả phí cao cấp | Phải tự cài plugin / audio file | Tích hợp sẵn Web Speech API bản xứ 100% miễn phí |
| **Luyện tập trắc nghiệm** | Có | Hạn chế | Tự động sinh bài thi 4 đáp án theo bộ thẻ |
| **Quản trị mã nguồn** | Mã nguồn đóng | Python phức tạp | Java Web chuẩn MVC, dễ đọc, dễ giải trình |

### 1.4. Đề xuất giải pháp website FlashEnglish
Dự án **FlashEnglish** xây dựng một hệ thống website tinh gọn, tập trung tối đa vào trải nghiệm học tập:
- Hệ thống phân nhóm từ vựng theo các kỳ thi và chủ đề thiết thực: TOEIC 600 từ, IELTS Academic, Tiếng Anh chuyên ngành IT, Giao tiếp đời sống.
- Giao diện thẻ học chuẩn 3D tối giản, tinh tế, sử dụng bảng màu hiện đại Indigo/Slate, hoàn toàn loại bỏ các hiệu ứng hào nhoáng, giật lag hay CSS rườm rà.
- Đầy đủ tính năng: Học thẻ, phát âm, trắc nghiệm 4 đáp án, tính điểm, lưu lịch sử học tập và quản lý CRUD bộ thẻ cá nhân.

---

# CHƯƠNG 2: PHÂN TÍCH VÀ THIẾT KẾ CỦA HỆ THỐNG CHƯƠNG TRÌNH

### 2.1. Yêu cầu nghiệp vụ và kỹ thuật của hệ thống

#### 2.1.1. Yêu cầu chức năng
1. **Quản lý tài khoản & phân quyền (Authentication & Authorization):**
   - Đăng ký tài khoản học viên mới với kiểm tra ràng buộc dữ liệu.
   - Đăng nhập bảo mật với mật khẩu mã hóa SHA-256.
   - Đăng xuất an toàn, phân chia vai trò Quản trị viên (ADMIN) và Học viên (LEARNER).
   - Xem và cập nhật thông tin hồ sơ cá nhân.
2. **Quản lý danh mục và bộ thẻ (Deck Management):**
   - Xem danh sách bộ thẻ theo từng danh mục (TOEIC, IELTS, IT, Giao tiếp).
   - Tìm kiếm bộ thẻ theo từ khóa tên hoặc mô tả.
   - Tạo bộ thẻ mới, cập nhật thông tin, xóa bộ thẻ.
   - Thêm mới, chỉnh sửa, xóa thẻ từ vựng (Word, Phonetic IPA, Word Type, Meaning, Definition, Example, Synonyms).
3. **Phân hệ học tương tác Flashcard (Study Module):**
   - Lật thẻ 3D qua lại giữa mặt trước (Từ + IPA + Ví dụ) và mặt sau (Nghĩa tiếng Việt + Định nghĩa + Từ đồng nghĩa).
   - Phát âm tiếng Anh chuẩn bản xứ qua Web Speech API.
   - Đánh giá mức độ nhớ: "Chưa nhớ" (Rating 1), "Đang nhớ" (Rating 2), "Đã thuộc" (Rating 3).
   - Điều hướng chuyển tiếp thẻ (Trước/Sau) và hỗ trợ hệ thống phím tắt thuận tiện (Space, Mũi tên, Phím 1, 2, 3, Phím S).
   - Lưu tiến độ học tập và tự động tính phần trăm ghi nhớ của từng bộ thẻ.
   - Đặt lại (Reset) tiến độ để ôn tập lại bộ thẻ từ đầu.
4. **Phân hệ kiểm tra trắc nghiệm (Quiz Module):**
   - Tự động sinh câu hỏi trắc nghiệm 4 lựa chọn từ các thẻ trong bộ.
   - Lấy ngẫu nhiên các nghĩa gây nhiễu (distractors) hợp lý.
   - Chấm điểm tự động, tính thời gian làm bài và hiển thị bảng đối chiếu đáp án chi tiết.
   - Lưu lịch sử điểm số vào hồ sơ người dùng.

#### 2.1.2. Yêu cầu phi chức năng
- **Tính khả dụng (Usability):** Giao diện sạch sẽ, thân thiện, tương thích màn hình máy tính và điện thoại thông minh (Responsive Design).
- **Hiệu năng (Performance):** Phản hồi tức thì, chuyển thẻ học không bị tải lại toàn trang nhờ kết hợp JSON và DOM tương tác mượt mà.
- **Bảo mật (Security):** Toàn bộ mật khẩu được băm một chiều với SHA-256; dữ liệu gửi lên CSDL sử dụng PreparedStatement để phòng chống triệt để SQL Injection; bộ lọc AuthFilter ngăn chặn truy cập trái phép.
- **Tính toàn vẹn tiếng Việt:** Sử dụng EncodingFilter và bảng mã `utf8mb4_unicode_ci` xuyên suốt, bảo đảm tiếng Việt và ký tự phiên âm quốc tế IPA (/əˈbaɪd baɪ/) không bị lỗi font hay biến dạng ký tự.

---

### 2.2. Phân tích chức năng và Biểu đồ Use Case

Hệ thống bao gồm 2 tác nhân chính:
1. **Khách / Học viên (Learner):**
   - Đăng ký, Đăng nhập, Đăng xuất, Cập nhật thông tin cá nhân.
   - Xem kho từ vựng, tìm kiếm theo danh mục và từ khóa.
   - Xem chi tiết danh sách từ trong bộ thẻ.
   - Thực hiện phiên học Flashcard (lật thẻ, nghe phát âm, đánh giá nhớ từ).
   - Làm bài kiểm tra trắc nghiệm và xem kết quả.
   - Tạo, chỉnh sửa và quản lý các bộ thẻ cá nhân.
2. **Quản trị viên (Admin):**
   - Toàn quyền quản trị danh mục, bộ thẻ và từ vựng trong hệ thống.
   - Xem danh sách và thống kê toàn bộ người dùng, bộ thẻ, số lượng từ vựng.

```
+---------------------------------------------------------------------------------+
|                               HỆ THỐNG FLASHENGLISH                             |
|                                                                                 |
|   +-------------------+                                                         |
|   |   Đăng ký /       | <-------------------------------+                       |
|   |   Đăng nhập       |                                 |                       |
|   +-------------------+                                 |                       |
|                                                         |                       |
|   +-------------------+        +-------------------+    |     +---------------+ |
|   |  Duyệt kho từ &   | <----> |   Học Flashcard   | <--+---> |  HỌC VIÊN     | |
|   |  Tìm kiếm bộ thẻ  |        |  (Flip & Audio)   |    |     |  (Learner)    | |
|   +-------------------+        +-------------------+    |     +---------------+ |
|             ^                                           |             ^         |
|             |                  +-------------------+    |             |         |
|             +----------------> |  Làm trắc nghiệm  | <--+             |         |
|                                |  (Quiz 4 đáp án)  |                  |         |
|                                +-------------------+                  |         |
|                                                                       |         |
|   +-------------------+        +-------------------+                  |         |
|   |  Quản lý bộ thẻ   | <----> |  Quản lý từ vựng  | <----------------+         |
|   |  (CRUD Decks)     |        |  (CRUD Cards)     |                  |         |
|   +-------------------+        +-------------------+                  |         |
|             ^                            ^                            |         |
|             |                            |                            |         |
|             +----------------------------+--------------------+       |         |
|                                                               |       |         |
|   +-------------------+                                       |       |         |
|   |  Quản trị CSDL &  | <-------------------------------------+-------+         |
|   |  Thống kê hệ thống|                                       |                 |
|   +-------------------+                                       v                 |
|                                                       +---------------+         |
|                                                       | QUẢN TRỊ VIÊN |         |
|                                                       |    (Admin)    |         |
|                                                       +---------------+         |
+---------------------------------------------------------------------------------+
```

---

### 2.3. Đặc tả chi tiết các Use Case chính

#### Use Case 1: Học từ vựng qua thẻ Flashcard
- **Tác nhân:** Học viên.
- **Tiền điều kiện:** Học viên truy cập vào một bộ thẻ có chứa từ vựng.
- **Luồng sự kiện chính:**
  1. Người học chọn nút "Học ngay" tại trang chủ hoặc trang chi tiết bộ thẻ.
  2. Hệ thống tải dữ liệu thẻ từ cơ sở dữ liệu và hiển thị mặt trước của thẻ số 1 (Từ tiếng Anh, loại từ, phiên âm IPA, câu ví dụ).
  3. Trình duyệt tự động phát âm chuẩn xác từ vựng bằng Web Speech API.
  4. Người học suy nghĩ và nhấn vào thẻ (hoặc phím Space) để lật sang mặt sau.
  5. Mặt sau thẻ hiển thị nghĩa tiếng Việt, định nghĩa mở rộng và từ đồng nghĩa.
  6. Người học nhấn một trong ba nút đánh giá: "Chưa nhớ" (1), "Tạm ổn" (2), "Đã thuộc" (3).
  7. Hệ thống tự động gửi yêu cầu bất đồng bộ (AJAX POST `/study/progress`) để cập nhật CSDL và tự động chuyển sang thẻ tiếp theo.
  8. Khi hoàn thành toàn bộ các thẻ trong bộ, hệ thống hiển thị thông báo chúc mừng kèm gợi ý làm bài kiểm tra trắc nghiệm.

#### Use Case 2: Làm bài kiểm tra trắc nghiệm (Vocabulary Quiz)
- **Tác nhân:** Học viên.
- **Tiền điều kiện:** Bộ thẻ có tối thiểu 4 từ vựng.
- **Luồng sự kiện chính:**
  1. Người học nhấn nút "Làm bài trắc nghiệm" của bộ thẻ.
  2. Servlet tự động trích xuất các từ trong bộ, xáo trộn và tạo câu hỏi kèm 4 phương án lựa chọn (1 đáp án đúng và 3 đáp án gây nhiễu).
  3. Người học lần lượt chọn các đáp án A, B, C hoặc D cho từng câu hỏi.
  4. Người học nhấn nút "Hoàn thành & Nộp bài".
  5. Servlet tiếp nhận bài nộp, so sánh đáp án, tính điểm số, tỷ lệ % chính xác và thời gian làm bài, sau đó lưu kết quả vào bảng `quiz_results`.
  6. Màn hình trả về kết quả chi tiết từng câu hỏi, đánh dấu câu đúng (màu xanh lá) và câu sai (màu đỏ) kèm giải thích.

---

### 2.4. Thiết kế cơ sở dữ liệu (Database Design & ERD)

Cơ sở dữ liệu được thiết kế trên hệ quản trị **MySQL**, tuân thủ nghiêm ngặt các quy tắc chuẩn hóa dữ liệu (3NF), đảm bảo tính toàn vẹn tham chiếu với các ràng buộc khóa chính, khóa ngoại `ON DELETE CASCADE`.

#### Mô hình liên kết thực thể (ERD):
```
+----------------+        1:N        +----------------+        1:N        +----------------+
|   CATEGORIES   | ----------------- |     DECKS      | ----------------- |   FLASHCARDS   |
|----------------|                   |----------------|                   |----------------|
| PK  id         |                   | PK  id         |                   | PK  id         |
|     name       |                   | FK  category_id|                   | FK  deck_id    |
|     description|                   | FK  user_id    |                   |     word       |
|     icon       |                   |     title      |                   |     phonetic   |
|     created_at |                   |     description|                   |     word_type  |
+----------------+                   |     level      |                   |     meaning    |
                                     |     is_public  |                   |     definition |
                                     |     card_count |                   |     example    |
                                     +----------------+                   |     synonyms   |
                                             |                            +----------------+
                                             |                                    |
                                             | 1:N                                | 1:N
                                             |                                    |
+----------------+        1:N                |            +-----------------------+
|     USERS      | --------------------------+            |
|----------------|                                        v
| PK  id         | 1:N       +------------------------------------+
|     username   | --------> |           STUDY_PROGRESS           |
|     password   |           |------------------------------------|
|     full_name  |           | PK  id                             |
|     email      |           | FK  user_id                        |
|     role       |           | FK  card_id                        |
|     avatar     |           | FK  deck_id                        |
|     created_at |           |     status ('NEW/LEARNING/MASTERED')|
+----------------+           |     rating (1..3)                  |
        |                    |     review_count                   |
        | 1:N                |     last_reviewed                  |
        v                    +------------------------------------+
+------------------------------------+
|            QUIZ_RESULTS            |
|------------------------------------|
| PK  id                             |
| FK  user_id                        |
| FK  deck_id                        |
|     score                          |
|     total_questions                |
|     time_taken_seconds             |
|     created_at                     |
+------------------------------------+
```

#### Chi tiết cấu trúc các bảng dữ liệu:
1. **Bảng `users` (Người dùng hệ thống):**
   - `id` (INT, Auto Increment, Primary Key): Mã định danh người dùng.
   - `username` (VARCHAR(50), Unique, Not Null): Tên đăng nhập.
   - `password` (VARCHAR(255), Not Null): Mật khẩu băm một chiều SHA-256.
   - `full_name` (VARCHAR(100), Not Null): Họ và tên hiển thị.
   - `email` (VARCHAR(100), Unique, Not Null): Hộp thư điện tử.
   - `role` (VARCHAR(20), Default 'LEARNER'): Phân quyền ('ADMIN' hoặc 'LEARNER').
   - `created_at` (TIMESTAMP, Default CURRENT_TIMESTAMP): Thời điểm tạo tài khoản.

2. **Bảng `categories` (Danh mục chủ đề lớn):**
   - `id` (INT, Auto Increment, Primary Key): Mã danh mục.
   - `name` (VARCHAR(100), Unique, Not Null): Tên danh mục (ví dụ: TOEIC, IELTS, IT).
   - `description` (VARCHAR(255)): Giới thiệu khái quát danh mục.
   - `icon` (VARCHAR(50)): Biểu tượng minh họa.

3. **Bảng `decks` (Bộ thẻ từ vựng):**
   - `id` (INT, Auto Increment, Primary Key): Mã bộ thẻ.
   - `category_id` (INT, Foreign Key references `categories.id`): Thuộc danh mục nào.
   - `user_id` (INT, Foreign Key references `users.id`): Người khởi tạo bộ thẻ.
   - `title` (VARCHAR(150), Not Null): Tên bộ thẻ.
   - `description` (TEXT): Chi tiết phạm vi học tập của bộ thẻ.
   - `level` (VARCHAR(30), Default 'Intermediate'): Độ khó ('Beginner', 'Intermediate', 'Advanced').
   - `is_public` (BOOLEAN, Default TRUE): Cho phép cộng đồng cùng học.
   - `card_count` (INT, Default 0): Tổng số lượng thẻ từ vựng trong bộ (tự động đồng bộ).

4. **Bảng `flashcards` (Thẻ từ vựng tiếng Anh):**
   - `id` (INT, Auto Increment, Primary Key): Mã thẻ.
   - `deck_id` (INT, Foreign Key references `decks.id` ON DELETE CASCADE): Thuộc bộ thẻ nào.
   - `word` (VARCHAR(100), Not Null): Từ hoặc cụm từ tiếng Anh.
   - `phonetic` (VARCHAR(100)): Ký âm quốc tế IPA (ví dụ: `/əˈbaɪd baɪ/`).
   - `word_type` (VARCHAR(50)): Loại từ (noun, verb, adjective, adverb, idiom).
   - `meaning` (TEXT, Not Null): Nghĩa tiếng Việt.
   - `definition` (TEXT): Định nghĩa tiếng Anh chi tiết.
   - `example` (TEXT): Câu ví dụ tiếng Anh minh họa ngữ cảnh.
   - `example_meaning` (TEXT): Dịch nghĩa câu ví dụ.
   - `synonyms` (VARCHAR(255)): Các từ đồng nghĩa.

5. **Bảng `study_progress` (Tiến độ ghi nhớ của học viên):**
   - `id` (INT, Auto Increment, Primary Key).
   - `user_id`, `card_id`, `deck_id` (Foreign Keys).
   - `status` (VARCHAR(20)): 'NEW', 'LEARNING', 'MASTERED'.
   - `rating` (INT): 1 (Khó/Chưa nhớ), 2 (Tạm ổn), 3 (Đã thuộc).
   - `review_count` (INT, Default 0): Số lượt ôn tập thẻ.
   - `UNIQUE KEY (user_id, card_id)`: Đảm bảo mỗi học viên chỉ có một bản ghi tiến độ cho mỗi từ.

6. **Bảng `quiz_results` (Kết quả kiểm tra trắc nghiệm):**
   - `id` (INT, Auto Increment, Primary Key).
   - `user_id`, `deck_id` (Foreign Keys).
   - `score` (INT): Số câu trả lời đúng.
   - `total_questions` (INT): Tổng số câu hỏi trong đề.
   - `time_taken_seconds` (INT): Thời gian hoàn thành bài kiểm tra (giây).

---

### 2.5. Thiết kế kiến trúc phần mềm theo mô hình MVC

Hệ thống được thiết kế theo đúng chuẩn mô hình kiến trúc ba lớp **MVC (Model - View - Controller)** kết hợp mẫu thiết kế DAO (Data Access Object):

```
+------------------------------------------------------------------------------------+
|                                    TRÌNH DUYỆT (CLIENT)                            |
|                            HTML5, Clean CSS3, JavaScript (DOM, TTS)                |
+------------------------------------------------------------------------------------+
            |                                           ^
            | (1) HTTP Request (GET/POST)               | (6) Rendered HTML Page / JSON
            v                                           |
+------------------------------------------------------------------------------------+
|                       CONTROLLER TẦNG TRUNG TÂM (Java Servlet)                     |
|  - HomeServlet, AuthServlet, DeckServlet, DeckDetailServlet, DeckManageServlet    |
|  - FlashcardManageServlet, StudyServlet, QuizServlet, ProfileServlet              |
|  - EncodingFilter (UTF-8), AuthFilter (Bảo mật quyền truy cập)                     |
+------------------------------------------------------------------------------------+
      |                       ^                              |
      | (2) Gọi phương thức   | (4) Trả về Model Beans       | (5) Forward dữ liệu
      v                       |                              v
+-----------------------------+------+        +--------------------------------------+
|       TẦNG DAO & MODEL             |        |          VIEW (TẦNG HIỂN THỊ)        |
| - DBContext (Quản lý kết nối JDBC) |        | - JavaServer Pages (JSP)             |
| - UserDAO, CategoryDAO, DeckDAO    |        | - JSTL Tags (<c:forEach>, <c:if>)    |
| - FlashcardDAO, StudyProgressDAO   |        | - Component Header, Navbar, Footer   |
| - Model POJOs (User, Deck, Card...) |       | - Static CSS & Vanilla JS            |
+------------------------------------+        +--------------------------------------+
      |                       ^
      | (3) SQL Queries       | (3) ResultSets
      v                       |
+------------------------------------------------------------------------------------+
|                        CƠ SỞ DỮ LIỆU QUAN HỆ (MySQL Database)                       |
+------------------------------------------------------------------------------------+
```

- **Model (Mô hình dữ liệu):** Đại diện cho các đối tượng nghiệp vụ trong hệ thống (`User`, `Category`, `Deck`, `Flashcard`, `StudyProgress`, `QuizQuestion`, `QuizResult`). Các lớp thuần Java (POJO) đóng gói thuộc tính với phạm vi private cùng các phương thức Getter/Setter và Constructor.
- **View (Giao diện hiển thị):** Các file JSP (`.jsp`) kết hợp thư viện thẻ chuẩn JSTL để duyệt danh sách và hiển thị dữ liệu động một cách rõ ràng, không pha trộn mã lệnh Java scriptlet (`<% %>`) phức tạp, giúp mã nguồn tầng View cực kỳ trong sáng và dễ bảo trì.
- **Controller (Bộ điều khiển):** Các Servlet kế thừa từ `HttpServlet`, phụ trách tiếp nhận yêu cầu từ người dùng, kiểm tra tính hợp lệ của tham số, gọi các hàm nghiệp vụ tương ứng ở tầng DAO, sau đó gán dữ liệu vào `HttpServletRequest` (hoặc trả về JSON) và chuyển tiếp (Forward/Redirect) tới View tương ứng.
- **DAO (Data Access Object):** Lớp chuyên biệt đảm nhận toàn bộ việc kết nối cơ sở dữ liệu và thực thi các câu lệnh SQL thông qua JDBC `PreparedStatement`, giúp cách ly hoàn toàn mã lệnh truy xuất CSDL khỏi tầng xử lý logic.

---

### 2.6. Biểu đồ lớp (Class Diagram) và Biểu đồ tuần tự (Sequence Diagram)

#### 2.6.1. Biểu đồ lớp chính trong hệ thống (Tầng Model & DAO)
```
+--------------------------+           +--------------------------+
|          User            |           |         UserDAO          |
|--------------------------|           |--------------------------|
| - id: int                |           | + login(u, p): User      |
| - username: String       | <-------- | + register(u): boolean   |
| - password: String       |           | + findById(id): User     |
| - fullName: String       |           | + updateProfile(): bool  |
| - email: String          |           +--------------------------+
| - role: String           |
+--------------------------+

+--------------------------+           +--------------------------+
|          Deck            |           |         DeckDAO          |
|--------------------------|           |--------------------------|
| - id: int                |           | + findAll(): List<Deck>  |
| - title: String          | <-------- | + findById(id): Deck     |
| - description: String    |           | + create(d): boolean     |
| - level: String          |           | + update(d): boolean     |
| - cardCount: int         |           | + delete(id): boolean    |
+--------------------------+           +--------------------------+

+--------------------------+           +--------------------------+
|        Flashcard         |           |       FlashcardDAO       |
|--------------------------|           |--------------------------|
| - id: int                |           | + findByDeckId(): List   |
| - word: String           | <-------- | + findById(id): Flashcard|
| - phonetic: String       |           | + create(c): boolean     |
| - meaning: String        |           | + update(c): boolean     |
| - definition: String     |           | + delete(id): boolean    |
| - example: String        |           | + getRandomMeanings()    |
+--------------------------+           +--------------------------+
```

#### 2.6.2. Biểu đồ tuần tự: Luồng xử lý một lượt học Flashcard
```
Client (Browser)             StudyServlet              FlashcardDAO             Database (MySQL)
       |                          |                         |                          |
       |--- GET /study?deckId=1 ->|                         |                          |
       |                          |--- findByDeckId(1) ---->|                          |
       |                          |                         |--- SELECT * FROM ... --->|
       |                          |                         |<-- ResultSets -----------|
       |                          |<-- List<Flashcard> -----|                          |
       |                          |                                                    |
       |<-- Forward study.jsp ----| (Kèm chuỗi JSON cards)                             |
       |                                                                               |
  [Học viên xem thẻ, bấm lật và chọn Đánh giá nhớ từ]                                  |
       |                                                                               |
       |--- POST /study/progress (AJAX) ------------------->|                          |
       |    (cardId=1, rating=3)  |                         |                          |
       |                          |--- saveOrUpdateProgress |                          |
       |                          |    (userId, cardId...) >|--- INSERT/UPDATE ------->|
       |                          |                         |<-- OK -------------------|
       |<-- JSON {"success":true}-|                                                    |
  [Client tự động chuyển sang từ tiếp theo mà không cần tải lại trang]
```

---

# CHƯƠNG 3: CÀI ĐẶT VÀ TRIỂN KHAI

### 3.1. Môi trường phát triển và công cụ sử dụng
- **Ngôn ngữ lập trình:** Java (Tương thích Java 17 LTS, Java 21 LTS và Java 25).
- **Công nghệ nền tảng:** Java Servlet API 4.0, JavaServer Pages (JSP) 2.3, JSTL 1.2.
- **Hệ quản trị cơ sở dữ liệu:** MySQL Server phiên bản 8.0 (kèm cơ chế dự phòng tự động H2 Database).
- **Hệ thống quản lý gói & build:** Apache Maven 3.9+.
- **Máy chủ Web (Servlet Container):**
  - Tích hợp Embedded Apache Tomcat 9.0.86 (Khởi chạy bằng lệnh `mvn exec:java`).
  - Đóng gói chuẩn `flashcard-english.war` để triển khai lên máy chủ Tomcat 8.5/9/10 độc lập.
- **Thư viện phụ trợ:**
  - `mysql-connector-j:8.3.0` (Driver kết nối CSDL MySQL).
  - `gson:2.10.1` (Thư viện xử lý dữ liệu JSON gọn nhẹ).
  - Web Speech API (API bản xứ có sẵn trên trình duyệt Chrome, Edge, Firefox, Safari để phát âm từ vựng).

### 3.2. Cấu trúc tổ chức thư mục mã nguồn
Dự án được cấu trúc bài bản theo chuẩn Maven Web Application:

```
Flash-Card-English/
├── pom.xml                                   # Cấu hình dependency Maven và build plugin
├── database.sql                              # Kịch bản DDL tạo bảng và dữ liệu mẫu MySQL
├── Baocao.docx                               # Báo cáo đồ án Word theo mẫu Thầy Mai Văn Hà
├── README.md                                 # Hướng dẫn chi tiết cài đặt và vận hành hệ thống
└── src/
    └── main/
        ├── java/com/flashcard/
        │   ├── Main.java                     # Lớp khởi chạy Embedded Tomcat 1-click execution
        │   ├── model/                        # Các lớp POJO nghiệp vụ (Model)
        │   │   ├── User.java
        │   │   ├── Category.java
        │   │   ├── Deck.java
        │   │   ├── Flashcard.java
        │   │   ├── StudyProgress.java
        │   │   ├── QuizQuestion.java
        │   │   └── QuizResult.java
        │   ├── dao/                          # Các lớp truy xuất CSDL (DAO)
        │   │   ├── DBContext.java            # Quản lý kết nối JDBC thông minh & linh hoạt
        │   │   ├── UserDAO.java
        │   │   ├── CategoryDAO.java
        │   │   ├── DeckDAO.java
        │   │   ├── FlashcardDAO.java
        │   │   ├── StudyProgressDAO.java
        │   │   └── QuizResultDAO.java
        │   ├── controller/                   # Các Servlet xử lý yêu cầu (Controller)
        │   │   ├── HomeServlet.java          # Điều khiển trang chủ
        │   │   ├── AuthServlet.java          # Đăng nhập, đăng ký, đăng xuất
        │   │   ├── DeckServlet.java          # Danh sách bộ thẻ & tìm kiếm
        │   │   ├── DeckDetailServlet.java    # Chi tiết bộ thẻ & danh sách từ
        │   │   ├── DeckManageServlet.java    # Thao tác CRUD bộ thẻ
        │   │   ├── FlashcardManageServlet.java# Thao tác CRUD thẻ từ vựng
        │   │   ├── StudyServlet.java         # Điều khiển phiên học Flashcard & AJAX
        │   │   ├── QuizServlet.java          # Điều khiển bài trắc nghiệm & chấm điểm
        │   │   └── ProfileServlet.java       # Hồ sơ cá nhân & tiến độ học
        │   ├── filter/                       # Các bộ lọc xử lý trung gian (Filter)
        │   │   ├── EncodingFilter.java       # Ép chuẩn bảng mã UTF-8
        │   │   └── AuthFilter.java           # Kiểm soát bảo vệ URL yêu cầu đăng nhập
        │   └── util/
        │       └── PasswordUtil.java         # Mã hóa và kiểm tra mật khẩu SHA-256
        ├── resources/
        │   ├── db.properties                 # File cấu hình kết nối CSDL (Host, Port, User)
        │   └── database.sql                  # Bản sao script dữ liệu nạp tự động khi cần
        └── webapp/
            ├── WEB-INF/
            │   ├── web.xml                   # Bộ mô tả triển khai Web Descriptor chuẩn
            │   └── views/                    # Các trang hiển thị giao diện (View)
            │       ├── common/               # Header, Footer, Navbar dùng chung
            │       ├── home/                 # Giao diện trang chủ (index.jsp)
            │       ├── auth/                 # Giao diện Đăng nhập & Đăng ký
            │       ├── deck/                 # Danh sách, chi tiết, tạo sửa bộ thẻ
            │       ├── study/                # Màn hình học Flashcard & làm trắc nghiệm
            │       ├── manage/               # Form thêm/sửa từ vựng
            │       └── profile/              # Trang cá nhân và bảng kết quả
            └── static/
                ├── css/style.css             # Thiết kế hệ thống Clean CSS3 (No-slop)
                └── js/study.js               # Logic tương tác lật thẻ 3D, TTS & AJAX
```

---

### 3.3. Hiện thực hóa các lớp thành phần

#### 3.3.1. Lớp quản lý kết nối CSDL thông minh (`DBContext.java`)
Lớp `DBContext` đảm bảo tính linh hoạt tối đa khi chạy thử trên bất kỳ máy tính nào của giảng viên hay sinh viên:
- Đọc cấu hình từ file `db.properties` (hỗ trợ cổng Docker 3307).
- Nếu không kết nối được cổng 3307, lớp tự động thử kết nối cổng chuẩn MySQL 3306 với mật khẩu rỗng (chuẩn môi trường XAMPP/WAMP phổ biến của sinh viên).
- Nếu máy tính chưa bật dịch vụ MySQL, lớp tự động kích hoạt cơ chế CSDL H2 In-Memory dự phòng và tự động nạp toàn bộ cấu trúc bảng và dữ liệu mẫu từ `database.sql`, đảm bảo chương trình không bao giờ bị gián đoạn hay phát sinh lỗi kết nối.

#### 3.3.2. Bộ lọc bảng mã UTF-8 (`EncodingFilter.java`)
Được đăng ký khớp với mẫu đường dẫn `/*`, đảm bảo mọi văn bản tiếng Việt có dấu và các ký tự phiên âm IPA không bao giờ bị lỗi hiển thị:
```java
request.setCharacterEncoding("UTF-8");
response.setCharacterEncoding("UTF-8");
response.setContentType("text/html; charset=UTF-8");
chain.doFilter(request, response);
```

#### 3.3.3. Trình phát âm bản xứ Web Speech API và Lật thẻ 3D
Logic trong `study.js` tận dụng bộ máy SpeechSynthesis có sẵn trong các trình duyệt hiện đại:
```javascript
function speak(text) {
  if (!('speechSynthesis' in window)) return;
  window.speechSynthesis.cancel();
  const utterance = new SpeechSynthesisUtterance(text);
  utterance.lang = 'en-US';
  utterance.rate = 0.9;
  window.speechSynthesis.speak(utterance);
}
```
Thẻ từ vựng được điều khiển lật 3D thông qua CSS `transform: rotateY(180deg)` kết hợp `backface-visibility: hidden` và `perspective: 1200px`, đem lại chuyển động mượt mà, chân thực như đang cầm thẻ giấy thực tế trên tay.

---

### 3.4. Hướng dẫn cài đặt cơ sở dữ liệu và triển khai chương trình

#### Cách 1: Chạy trực tiếp siêu tốc bằng Maven (Khuyên dùng)
1. Mở cửa sổ dòng lệnh Terminal tại thư mục gốc của dự án (`Flash-Card-English/`).
2. Biên dịch và khởi chạy ứng dụng bằng một câu lệnh duy nhất:
   ```bash
   mvn compile exec:java
   ```
3. Mở trình duyệt Web và truy cập vào địa chỉ:
   ```
   http://localhost:8088/
   ```

#### Cách 2: Triển khai lên máy chủ Apache Tomcat độc lập (Eclipse / IntelliJ / NetBeans)
1. Tạo CSDL MySQL:
   - Mở MySQL Workbench hoặc phpMyAdmin.
   - Nhập (Import) file `database.sql` đính kèm trong thư mục gốc.
2. Kiểm tra thông tin tài khoản MySQL trong file `src/main/resources/db.properties` (mặc định port 3306 hoặc 3307, user `root`).
3. Đóng gói file `.war`:
   ```bash
   mvn clean package -DskipTests
   ```
4. Copy file `target/flashcard-english.war` vào thư mục `webapps/` của Tomcat hoặc mở dự án trong IDE và cấu hình Run/Debug trên Tomcat Server.

#### Danh sách tài khoản thử nghiệm có sẵn trong CSDL:
- **Tài khoản Học viên:** `student` / Mật khẩu: `123456`
- **Tài khoản Quản trị:** `admin` / Mật khẩu: `admin123`

---

### 3.5. Kết quả thực nghiệm các chức năng chính

1. **Giao diện Trang chủ (Home Page):**
   - Banner giới thiệu trực quan, tóm tắt các tính năng nổi bật.
   - 4 ô thống kê tự động (Tổng số từ vựng, số bộ thẻ, tỷ lệ từ đã thuộc cá nhân, số học viên).
   - Thanh lọc nhanh danh mục chủ đề (Tất cả, TOEIC, IELTS, IT, Giao tiếp).
   - Thẻ hiển thị từng bộ thẻ với thanh tiến độ ghi nhớ (Progress bar), nhãn phân loại trình độ và nút tắt "Học ngay", "Trắc nghiệm", "Chi tiết".
2. **Giao diện Chi tiết bộ thẻ (Deck Detail):**
   - Liệt kê toàn bộ danh sách thẻ từ vựng trong bộ.
   - Hiển thị đầy đủ phiên âm IPA, loại từ, nghĩa tiếng Việt, câu ví dụ tiếng Anh kèm bản dịch.
   - Nút loa nghe phát âm tức thì cho từng từ vựng.
   - Nút thao tác Thêm từ mới, Sửa, Xóa thẻ dành cho tác giả hoặc quản trị viên.
3. **Giao diện Học Flashcard tương tác (Study Session):**
   - Thanh tiến trình hiển thị vị trí thẻ hiện tại (Ví dụ: 3/8 thẻ).
   - Thẻ 3D với hiệu ứng lật mượt mà khi click chuột hoặc bấm phím Space.
   - Mặt trước: Từ vựng to rõ, phiên âm, nút loa phát âm tự động, câu ví dụ ngữ cảnh.
   - Mặt sau: Nghĩa tiếng Việt, định nghĩa học thuật, từ đồng nghĩa.
   - 3 nút đánh giá màu sắc trực quan: Chưa nhớ (Đỏ), Đang nhớ (Vàng), Đã thuộc (Xanh lá).
   - Hỗ trợ đầy đủ phím tắt bàn phím tiện dụng.
   - Modal chúc mừng khi hoàn thành tất cả các thẻ trong bộ.
4. **Giao diện Bài kiểm tra trắc nghiệm (Vocabulary Quiz):**
   - Đề thi gồm các câu hỏi 4 lựa chọn (A, B, C, D) được sinh tự động.
   - Chấm điểm chuẩn xác, lưu kết quả làm bài vào cơ sở dữ liệu.
   - Trang kết quả hiển thị tỷ lệ % đúng, thời gian làm bài, huy hiệu xếp loại và chi tiết đáp án của từng câu hỏi.
5. **Giao diện Hồ sơ cá nhân (Learner Profile):**
   - Tổng kết tiến độ tích lũy: Số từ đã thuộc, số từ đang học, tổng từ đã tiếp cận.
   - Bảng lịch sử các bài kiểm tra trắc nghiệm gần đây.
   - Form cập nhật thông tin cá nhân.

---

# KẾT LUẬN

### 5.1. Kết quả đạt được của dự án
1. **Về mặt học thuật:**
   - Hoàn thành đầy đủ và xuất sắc yêu cầu bài tập nhóm của học phần Lập trình Web do Thầy Mai Văn Hà hướng dẫn.
   - Ứng dụng chuẩn mực kiến trúc MVC: Tách biệt rõ ràng tầng Model, View, Controller và DAO.
   - Mã nguồn được viết cẩn thận, dễ đọc, dễ hiểu, có chú thích chi tiết bằng tiếng Việt, giúp mọi thành viên trong nhóm tự tin thuyết trình và bảo vệ đề tài.
2. **Về mặt thẩm mỹ và trải nghiệm:**
   - Thiết kế giao diện hiện đại, tinh giản theo chuẩn thiết kế quốc tế (Clean UI/UX), hoàn toàn không có CSS rác, không hiệu ứng rối mắt.
   - Trải nghiệm học Flashcard 3D mượt mà, tích hợp âm thanh phát âm bản xứ chân thực mà không phụ thuộc vào dịch vụ bên thứ ba mất phí.
3. **Về mặt kỹ thuật:**
   - Cơ chế kết nối CSDL linh hoạt: Hỗ trợ cả MySQL chính thức lẫn H2 Database dự phòng, chạy được trên mọi môi trường chấm bài.
   - Cơ chế bảo mật an toàn: Mật khẩu băm SHA-256, PreparedStatement chống SQL Injection, Bộ lọc xác thực AuthFilter và bộ lọc mã hóa UTF-8.

### 5.2. Các mặt còn hạn chế
- Hệ thống hiện tại mới hỗ trợ hình thức trắc nghiệm 4 đáp án; chưa có dạng bài tập gõ từ kiểm tra chính tả (Spelling test).
- Chưa có tính năng chia sẻ bộ thẻ qua mạng xã hội hoặc xuất danh sách từ ra file PDF / Excel.

### 5.3. Hướng phát triển trong tương lai
- Phát triển thuật toán lặp lại ngắt quãng SM-2 (SuperMemo 2) để tính toán chính xác ngày cần ôn tập lại của từng từ.
- Bổ sung chức năng nhập/xuất từ vựng hàng loạt từ file Excel (CSV / XLSX).
- Phát triển ứng dụng di động đa nền tảng kết nối qua RESTful API để đồng bộ tiến độ học mọi lúc mọi nơi.

---

# CÔNG VIỆC CỦA CÁC THÀNH VIÊN TRONG NHÓM

Bảng tổng kết phân công trách nhiệm và tỷ lệ phần trăm đóng góp của các thành viên trong nhóm thực hiện đề tài:

| STT | Họ và tên sinh viên | Mã số sinh viên | Vai trò | Nhiệm vụ chính phụ trách | Đánh giá hoàn thành (%) |
| :---: | :--- | :---: | :---: | :--- | :---: |
| **1** | **Nguyễn Văn A** | 22001001 | Trưởng nhóm | - Phân tích yêu cầu hệ thống và thiết kế kiến trúc MVC<br>- Thiết kế cơ sở dữ liệu MySQL (`database.sql`)<br>- Hiện thực các Servlet chính: `HomeServlet`, `DeckServlet`, `DeckDetailServlet`<br>- Tổng hợp mã nguồn và chạy nghiệm thu sản phẩm | **100%** |
| **2** | **Trần Thị B** | 22001002 | Thành viên | - Thiết kế và xây dựng tầng DAO (`DBContext`, `DeckDAO`, `FlashcardDAO`)<br>- Hiện thực module học Flashcard tương tác 3D (`StudyServlet`, `study.js`)<br>- Tích hợp Text-to-Speech phát âm bản xứ (Web Speech API)<br>- Viết Báo cáo Chương 1 và Chương 2 | **100%** |
| **3** | **Lê Văn C** | 22001003 | Thành viên | - Hiện thực phân hệ Quản lý tài khoản (`AuthServlet`, `UserDAO`, `PasswordUtil`)<br>- Xây dựng bộ lọc mã hóa `EncodingFilter` và kiểm soát quyền `AuthFilter`<br>- Thiết kế và hoàn thiện giao diện Clean CSS (`style.css`), đảm bảo không slop<br>- Hiện thực trang Hồ sơ cá nhân (`ProfileServlet`) | **100%** |
| **4** | **Phạm Thị D** | 22001004 | Thành viên | - Hiện thực phân hệ Kiểm tra trắc nghiệm (`QuizServlet`, `QuizResultDAO`)<br>- Thu thập và biên soạn dữ liệu từ vựng mẫu (TOEIC, IELTS, IT, Giao tiếp)<br>- Thực hiện kiểm thử toàn diện các chức năng và sửa lỗi giao diện<br>- Viết Báo cáo Chương 3, Kết luận và đóng gói tài liệu nộp | **100%** |

---

*Hà Nội, tháng 11 năm 2026*  
**ĐẠI DIỆN NHÓM SINH VIÊN**  
*(Ký và ghi rõ họ tên)*
