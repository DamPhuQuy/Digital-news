
USE news_db;

SET NAMES utf8mb4;

START TRANSACTION;


-- 1. USERS

INSERT INTO users (
    display_name, email, password_hash, role
)
VALUES
(
    'Quản trị viên',
    'admin@news.test',
    '$2a$12$KYgIAtvL/1fiMWAhByWckufmZo3/yg0dfJ94fOtgNOthycgEBDhGK',
    'ADMIN'
),
(
    'Nguyễn Văn Minh',
    'reporter1@news.test',
    '$2a$12$IwyhvoxCSfCdZ4ppJbDjTuZE46w/A52WYnEcmtVGF3GCwjAyuqd4m',
    'REPORTER'
),
(
    'Trần Thị Linh',
    'reporter2@news.test',
    '$2a$12$pUbnpnIv0l9rP0mwy1JPy.eV/1R5PyvGL.X9RNyLAZVLCC311V3om',
    'REPORTER'
);


-- 2. CATEGORIES

INSERT INTO categories (name)
VALUES
    ('Công nghệ'),
    ('Giáo dục'),
    ('Thể thao');


-- 3. GET GENERATED IDS

SET @reporter1 = (
    SELECT id FROM users
    WHERE email = 'reporter1@news.test'
);

SET @reporter2 = (
    SELECT id FROM users
    WHERE email = 'reporter2@news.test'
);

SET @technology = (
    SELECT id FROM categories
    WHERE name = 'Công nghệ'
);

SET @education = (
    SELECT id FROM categories
    WHERE name = 'Giáo dục'
);

SET @sports = (
    SELECT id FROM categories
    WHERE name = 'Thể thao'
);


-- 4. PUBLISHED ARTICLES

INSERT INTO articles (
    author_id, category_id, title, summary,
    content, status, created_at, published_at
)
VALUES
(
    @reporter1, @technology,
    'Trí tuệ nhân tạo trong đời sống',
    'Tìm hiểu các ứng dụng của AI.',
    'Trí tuệ nhân tạo đang được ứng dụng trong nhiều lĩnh vực như giáo dục, y tế và sản xuất.',
    'PUBLISHED',
    '2026-11-01 08:00:00',
    '2026-11-02 09:00:00'
),
(
    @reporter2, @technology,
    'Những kiến thức nền tảng về Data Engineering',
    'Vai trò của kỹ sư dữ liệu.',
    'Data Engineering tập trung vào xây dựng hệ thống thu thập, xử lý và lưu trữ dữ liệu.',
    'PUBLISHED',
    '2026-11-02 08:00:00',
    '2026-11-03 09:00:00'
),
(
    @reporter1, @technology,
    'Tìm hiểu cơ sở dữ liệu MySQL',
    'Các khái niệm cơ bản của MySQL.',
    'MySQL là hệ quản trị cơ sở dữ liệu quan hệ hỗ trợ SQL, transaction và index.',
    'PUBLISHED',
    '2026-11-03 08:00:00',
    '2026-11-04 09:00:00'
),
(
    @reporter2, @technology,
    'Bảo mật thông tin trong ứng dụng web',
    'Các nguyên tắc bảo mật cơ bản.',
    'Ứng dụng web cần xác thực người dùng, kiểm soát quyền truy cập và bảo vệ dữ liệu.',
    'PUBLISHED',
    '2026-11-04 08:00:00',
    '2026-11-05 09:00:00'
),
(
    @reporter1, @education,
    'Phương pháp tự học lập trình hiệu quả',
    'Xây dựng thói quen học lập trình.',
    'Người học cần kết hợp kiến thức lý thuyết với thực hành và các dự án nhỏ.',
    'PUBLISHED',
    '2026-11-05 08:00:00',
    '2026-11-06 09:00:00'
),
(
    @reporter2, @education,
    'Kỹ năng làm việc nhóm của sinh viên',
    'Tổ chức và phối hợp công việc.',
    'Làm việc nhóm hiệu quả đòi hỏi phân chia trách nhiệm rõ ràng và giao tiếp thường xuyên.',
    'PUBLISHED',
    '2026-11-06 08:00:00',
    '2026-11-07 09:00:00'
),
(
    @reporter1, @education,
    'Ứng dụng công nghệ trong giáo dục',
    'Công nghệ hỗ trợ hoạt động học tập.',
    'Các nền tảng học trực tuyến giúp người học tiếp cận tài liệu và trao đổi kiến thức.',
    'PUBLISHED',
    '2026-11-07 08:00:00',
    '2026-11-08 09:00:00'
),
(
    @reporter2, @education,
    'Kinh nghiệm thực hiện đồ án đại học',
    'Những bước chuẩn bị cho đồ án.',
    'Sinh viên cần phân tích yêu cầu, lập kế hoạch, triển khai và kiểm thử sản phẩm.',
    'PUBLISHED',
    '2026-11-08 08:00:00',
    '2026-11-09 09:00:00'
),
(
    @reporter1, @sports,
    'Lợi ích của việc tập thể dục mỗi ngày',
    'Xây dựng lối sống năng động.',
    'Hoạt động thể chất thường xuyên góp phần cải thiện sức khỏe và thể lực.',
    'PUBLISHED',
    '2026-11-09 08:00:00',
    '2026-11-10 09:00:00'
),
(
    @reporter2, @sports,
    'Tìm hiểu chiến thuật trong bóng đá',
    'Vai trò của chiến thuật đội bóng.',
    'Chiến thuật giúp tổ chức đội hình, phối hợp cầu thủ và triển khai lối chơi.',
    'PUBLISHED',
    '2026-11-10 08:00:00',
    '2026-11-11 09:00:00'
),
(
    @reporter1, @sports,
    'Những nguyên tắc tập luyện sức mạnh',
    'Tìm hiểu cách tổ chức buổi tập.',
    'Chương trình tập luyện cần phù hợp với mục tiêu và khả năng phục hồi của mỗi người.',
    'PUBLISHED',
    '2026-11-11 08:00:00',
    '2026-11-12 09:00:00'
),
(
    @reporter2, @sports,
    'Kỹ năng phối hợp trong thể thao đồng đội',
    'Tầm quan trọng của tinh thần đồng đội.',
    'Giao tiếp và phối hợp tốt giúp các thành viên phát huy thế mạnh trong thi đấu.',
    'PUBLISHED',
    '2026-11-12 08:00:00',
    '2026-11-12 09:00:00'
);


-- 5. DRAFT ARTICLES

INSERT INTO articles (
    author_id, category_id, title, summary,
    content, status
)
VALUES
(
    @reporter1, @technology,
    'Tìm hiểu Apache Kafka',
    'Bản nháp về hệ thống streaming.',
    'Apache Kafka hỗ trợ truyền tải và xử lý các luồng sự kiện.',
    'DRAFT'
),
(
    @reporter2, @education,
    'Phương pháp học tiếng Anh chuyên ngành',
    'Bản nháp về kỹ năng ngoại ngữ.',
    'Người học có thể kết hợp đọc tài liệu kỹ thuật với thực hành giao tiếp.',
    'DRAFT'
);


-- 6. PENDING ARTICLES

INSERT INTO articles (
    author_id, category_id, title, summary,
    content, status
)
VALUES
(
    @reporter1, @technology,
    'Tổng quan về điện toán đám mây',
    'Giới thiệu các mô hình dịch vụ cloud.',
    'Điện toán đám mây cung cấp tài nguyên tính toán và lưu trữ theo nhu cầu.',
    'PENDING'
),
(
    @reporter2, @sports,
    'Xây dựng kế hoạch tập luyện thể thao',
    'Lập kế hoạch phù hợp với mục tiêu.',
    'Kế hoạch tập luyện cần cân đối giữa cường độ vận động và thời gian nghỉ ngơi.',
    'PENDING'
);


-- 7. REJECTED ARTICLES

INSERT INTO articles (
    author_id, category_id, title, summary,
    content, status, rejection_reason
)
VALUES
(
    @reporter1, @technology,
    'Xu hướng phát triển công nghệ dữ liệu',
    'Tổng quan các công nghệ xử lý dữ liệu.',
    'Các công nghệ dữ liệu hỗ trợ xây dựng hệ thống phân tích và xử lý thông tin.',
    'REJECTED',
    'Cần bổ sung nguồn tham khảo và ví dụ minh họa.'
),
(
    @reporter2, @education,
    'Đổi mới phương pháp giảng dạy',
    'Tìm hiểu phương pháp giảng dạy hiện đại.',
    'Các phương pháp giảng dạy cần hướng tới sự tham gia chủ động của người học.',
    'REJECTED',
    'Cần chỉnh sửa tiêu đề và bổ sung dẫn chứng.'
);

COMMIT;