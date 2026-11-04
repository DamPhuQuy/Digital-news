-- ==============================================================================
-- BÀI TẬP NHÓM: WEBSITE HỌC TIẾNG ANH QUA FLASHCARD (JSP/SERVLET MVC)
-- HỆ THỐNG CƠ SỞ DỮ LIỆU: MySQL
-- Tên cơ sở dữ liệu: flashcard_db
-- Bảng mã: utf8mb4_unicode_ci (Hỗ trợ tiếng Việt và ký tự phiên âm IPA đầy đủ)
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

CREATE DATABASE IF NOT EXISTS flashcard_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE flashcard_db;

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET character_set_client = utf8mb4;
SET character_set_connection = utf8mb4;
SET character_set_results = utf8mb4;

-- 1. XÓA BẢNG CŨ NẾU ĐÃ TỒN TẠI (Thứ tự xóa theo ràng buộc khóa ngoại)
DROP TABLE IF EXISTS quiz_results;
DROP TABLE IF EXISTS study_progress;
DROP TABLE IF EXISTS flashcards;
DROP TABLE IF EXISTS decks;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

-- 2. BẢNG NGƯỜI DÙNG (users)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- Mật khẩu mã hóa SHA-256
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    role VARCHAR(20) NOT NULL DEFAULT 'LEARNER', -- 'ADMIN' hoặc 'LEARNER'
    avatar VARCHAR(255) DEFAULT 'default-avatar.png',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. BẢNG DANH MỤC / CHỦ ĐỀ CHÍNH (categories)
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),
    icon VARCHAR(50) DEFAULT 'book',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. BẢNG BỘ THẺ / DECK (decks)
CREATE TABLE decks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    user_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    level VARCHAR(30) DEFAULT 'Intermediate', -- 'Beginner', 'Intermediate', 'Advanced'
    is_public BOOLEAN DEFAULT TRUE,
    card_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_deck_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE,
    CONSTRAINT fk_deck_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. BẢNG THẺ TỪ VỰNG FLASHCARD (flashcards)
CREATE TABLE flashcards (
    id INT AUTO_INCREMENT PRIMARY KEY,
    deck_id INT NOT NULL,
    word VARCHAR(100) NOT NULL,
    phonetic VARCHAR(100),       -- Phiên âm quốc tế IPA, ví dụ: /əˈbændən/
    word_type VARCHAR(50),       -- Loại từ: noun, verb, adjective, adverb, idiom
    meaning TEXT NOT NULL,       -- Nghĩa tiếng Việt
    definition TEXT,             -- Định nghĩa tiếng Anh
    example TEXT,                -- Câu ví dụ tiếng Anh
    example_meaning TEXT,        -- Dịch nghĩa câu ví dụ
    synonyms VARCHAR(255),       -- Từ đồng nghĩa
    image_url VARCHAR(255),      -- Đường dẫn ảnh nếu có
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_card_deck FOREIGN KEY (deck_id) REFERENCES decks(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. BẢNG TIẾN ĐỘ HỌC TẬP (study_progress)
CREATE TABLE study_progress (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    card_id INT NOT NULL,
    deck_id INT NOT NULL,
    status VARCHAR(20) DEFAULT 'NEW', -- 'NEW' (Chưa học), 'LEARNING' (Đang học), 'MASTERED' (Đã thuộc)
    rating INT DEFAULT 0,             -- Đánh giá: 1 (Khó/Chưa nhớ), 2 (Nhớ vừa), 3 (Dễ/Đã thuộc)
    review_count INT DEFAULT 0,       -- Số lần ôn tập
    last_reviewed TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_progress_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_progress_card FOREIGN KEY (card_id) REFERENCES flashcards(id) ON DELETE CASCADE,
    CONSTRAINT fk_progress_deck FOREIGN KEY (deck_id) REFERENCES decks(id) ON DELETE CASCADE,
    CONSTRAINT uk_user_card UNIQUE (user_id, card_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. BẢNG KẾT QUẢ BÀI KIỂM TRA TRẮC NGHIỆM (quiz_results)
CREATE TABLE quiz_results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    deck_id INT NOT NULL,
    score INT NOT NULL,
    total_questions INT NOT NULL,
    time_taken_seconds INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_quiz_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_quiz_deck FOREIGN KEY (deck_id) REFERENCES decks(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ==============================================================================
-- DỮ LIỆU MẪU BAN ĐẦU (SEED DATA)
-- ==============================================================================

-- Thêm người dùng mẫu
-- Mật khẩu đã mã hóa SHA-256:
-- admin123 -> 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9
-- 123456   -> 8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92
INSERT INTO users (id, username, password, full_name, email, role) VALUES
(1, 'admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'Quản Trị Viên', 'admin@flashcard.edu.vn', 'ADMIN'),
(2, 'student', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 'Nguyễn Văn Học', 'student@flashcard.edu.vn', 'LEARNER');

-- Thêm danh mục
INSERT INTO categories (id, name, description, icon) VALUES
(1, 'TOEIC Essential', 'Từ vựng cốt lõi thường xuất hiện trong đề thi TOEIC các phần Listening & Reading', 'briefcase'),
(2, 'IELTS Academic', 'Từ vựng học thuật cao cấp theo chủ đề nâng cao band điểm Writing & Speaking', 'academic-cap'),
(3, 'Công nghệ thông tin (IT)', 'Thuật ngữ chuyên ngành khoa học máy tính, phát triển phần mềm và công nghệ web', 'code'),
(4, 'Giao tiếp hàng ngày', 'Cụm từ, thành ngữ và cách diễn đạt tự nhiên chuẩn bản xứ', 'chat-bubble');

-- Thêm các bộ thẻ (decks)
INSERT INTO decks (id, category_id, user_id, title, description, level, is_public) VALUES
(1, 1, 1, 'TOEIC: Hợp đồng & Đàm phán', 'Tổng hợp từ vựng quan trọng về ký kết, điều khoản hợp đồng và thương lượng trong kinh doanh.', 'Intermediate', TRUE),
(2, 1, 1, 'TOEIC: Văn phòng & Nhân sự', 'Từ vựng về quy trình tuyển dụng, văn hóa làm việc và đời sống công sở.', 'Beginner', TRUE),
(3, 2, 1, 'IELTS: Môi trường & Khí hậu', 'Chủ đề quen thuộc trong Task 2 Writing và Speaking Part 3 với các từ vựng C1/C2.', 'Advanced', TRUE),
(4, 3, 1, 'IT: Lập trình & Kiến trúc phần mềm', 'Các khái niệm kỹ thuật phần mềm cần nắm cho lập trình viên và sinh viên CNTT.', 'Intermediate', TRUE),
(5, 4, 1, 'Giao tiếp: Thành ngữ phổ biến (Idioms)', 'Những câu thành ngữ ngắn gọn, biểu cảm thường dùng trong hội thoại đời thường.', 'Beginner', TRUE);

-- Thêm flashcards cho Bộ thẻ 1: TOEIC Hợp đồng & Đàm phán (deck_id = 1)
INSERT INTO flashcards (deck_id, word, phonetic, word_type, meaning, definition, example, example_meaning, synonyms) VALUES
(1, 'Abide by', '/əˈbaɪd baɪ/', 'verb', 'Tuân thủ, làm theo', 'To accept and follow out; to conform to a rule or decision.', 'Both parties agreed to abide by the terms of the contract.', 'Cả hai bên đã đồng ý tuân thủ các điều khoản của hợp đồng.', 'comply with, adhere to, follow'),
(1, 'Agreement', '/əˈɡriːmənt/', 'noun', 'Sự đồng thuận, thỏa thuận, hợp đồng', 'A mutual arrangement or a contract between two or more parties.', 'They signed a confidentiality agreement before sharing the business plan.', 'Họ đã ký một thỏa thuận bảo mật trước khi chia sẻ kế hoạch kinh doanh.', 'contract, accord, settlement'),
(1, 'Assurance', '/əˈʃʊərəns/', 'noun', 'Sự cam đoan, bảo đảm', 'A positive declaration intended to give confidence; a promise.', 'The supplier gave assurances that delivery would be on time.', 'Nhà cung cấp đã đưa ra những cam đoan rằng hàng sẽ giao đúng hạn.', 'guarantee, promise, pledge'),
(1, 'Cancellation', '/ˌkænsəˈleɪʃn/', 'noun', 'Sự hủy bỏ, việc bãi bỏ', 'The act of declaring that an arrangement is no longer valid.', 'The clause allows cancellation without penalty under extreme conditions.', 'Điều khoản cho phép hủy bỏ mà không bị phạt trong các điều kiện bất khả kháng.', 'revocation, termination, annulment'),
(1, 'Determine', '/dɪˈtɜːmɪn/', 'verb', 'Xác định, quyết định', 'To conclude or settle definitively by investigation or reasoning.', 'The court will determine the final financial compensation.', 'Tòa án sẽ xác định mức bồi thường tài chính cuối cùng.', 'decide, establish, resolve'),
(1, 'Obligate', '/ˈɒblɪɡeɪt/', 'verb', 'Bắt buộc, ràng buộc trách nhiệm', 'To bind legally or morally to do something.', 'The clause obligates the tenant to maintain the premises.', 'Điều khoản này ràng buộc người thuê phải bảo quản cơ sở vật chất.', 'bind, compel, require'),
(1, 'Party', '/ˈpɑːti/', 'noun', 'Bên tham gia (hợp đồng)', 'One of the persons or groups taking part in a legal transaction.', 'The contract is legally binding on both parties.', 'Hợp đồng này có hiệu lực pháp lý đối với cả hai bên.', 'signatory, participant'),
(1, 'Provision', '/prəˈvɪʒn/', 'noun', 'Điều khoản quy định', 'A condition or requirement in a legal document.', 'Under the provisions of the lease, no pets are allowed.', 'Theo các điều khoản quy định của hợp đồng thuê, không được phép nuôi thú cưng.', 'clause, stipulation, condition');

-- Thêm flashcards cho Bộ thẻ 2: TOEIC Văn phòng & Nhân sự (deck_id = 2)
INSERT INTO flashcards (deck_id, word, phonetic, word_type, meaning, definition, example, example_meaning, synonyms) VALUES
(2, 'Candidate', '/ˈkændɪdət/', 'noun', 'Ứng viên, người dự tuyển', 'A person who applies for a job or is nominated for election.', 'She was selected as the most promising candidate for the manager role.', 'Cô ấy được chọn là ứng viên tiềm năng nhất cho vị trí quản lý.', 'applicant, interviewee, nominee'),
(2, 'Collaborate', '/kəˈlæbəreɪt/', 'verb', 'Hợp tác, cộng tác làm việc', 'To work jointly with others or together on an activity or project.', 'Our team collaborates closely with marketing to design campaigns.', 'Nhóm chúng tôi hợp tác chặt chẽ với bộ phận marketing để thiết kế chiến dịch.', 'cooperate, team up, coordinate'),
(2, 'Appraisal', '/əˈpreɪzl/', 'noun', 'Sự đánh giá (năng lực, hiệu suất)', 'A formal assessment of the performance of an employee over time.', 'Annual performance appraisals help identify training needs.', 'Đánh giá năng lực hàng năm giúp xác định các nhu cầu đào tạo.', 'evaluation, assessment, review'),
(2, 'Promote', '/prəˈməʊt/', 'verb', 'Thăng chức, đề bạt', 'To raise someone to a higher position or rank.', 'He was promoted to senior software engineer after leading the launch.', 'Anh ấy đã được thăng chức lên kỹ sư phần mềm cao cấp sau khi dẫn dắt đợt phát hành.', 'advance, elevate, upgrade'),
(2, 'Resignation', '/ˌrezɪɡˈneɪʃn/', 'noun', 'Sự từ chức, đơn thôi việc', 'An act of retiring or giving up a position or office.', 'She handed in her formal resignation notice two weeks ago.', 'Cô ấy đã nộp đơn xin thôi việc chính thức từ hai tuần trước.', 'departure, departure notice, leaving'),
(2, 'Supervise', '/ˈsuːpəvaɪz/', 'verb', 'Giám sát, quản lý công việc', 'To observe and direct the execution of a task or project.', 'The project director supervises five regional engineering teams.', 'Giám đốc dự án giám sát năm nhóm kỹ thuật khu vực.', 'oversee, manage, inspect');

-- Thêm flashcards cho Bộ thẻ 3: IELTS Môi trường & Khí hậu (deck_id = 3)
INSERT INTO flashcards (deck_id, word, phonetic, word_type, meaning, definition, example, example_meaning, synonyms) VALUES
(3, 'Biodiversity', '/ˌbaɪəʊdaɪˈvɜːsəti/', 'noun', 'Đa dạng sinh học', 'The variety of plant and animal life in a particular habitat or ecosystem.', 'Preserving tropical biodiversity is crucial for maintaining global ecological balance.', 'Bảo tồn đa dạng sinh học nhiệt đới là rất quan trọng để duy trì cân bằng sinh thái toàn cầu.', 'ecological variety, flora and fauna'),
(3, 'Degradation', '/ˌdeɡrəˈdeɪʃn/', 'noun', 'Sự suy thoái, xuống cấp môi trường', 'The condition or process of a deteriorating environment or natural resource.', 'Soil degradation poses a severe threat to global food security.', 'Sự suy thoái đất đang đe dọa nghiêm trọng đến an ninh lương thực toàn cầu.', 'deterioration, depletion, decline'),
(3, 'Deforestation', '/diːˌfɒrɪˈsteɪʃn/', 'noun', 'Nạn phá rừng', 'The mass clearance or thinning of forests by humans.', 'Deforestation accelerates global warming by eliminating carbon sinks.', 'Nạn phá rừng đẩy nhanh sự nóng lên toàn cầu bằng cách triệt tiêu các bể hấp thụ carbon.', 'logging, forest clearance'),
(3, 'Sustainable', '/səˈsteɪnəbl/', 'adjective', 'Bền vững, duy trì lâu dài', 'Able to be maintained at a certain rate or level without exhausting resources.', 'The company shifted towards sustainable energy sources like solar and wind.', 'Công ty đã chuyển hướng sang các nguồn năng lượng bền vững như mặt trời và gió.', 'renewable, green, eco-friendly'),
(3, 'Precipitation', '/prɪˌsɪpɪˈteɪʃn/', 'noun', 'Lượng mưa, hiện tượng giáng thủy', 'Rain, snow, sleet, or hail that falls to or condenses on the ground.', 'Changing climate patterns have severely altered annual precipitation.', 'Sự biến đổi của các mô hình khí hậu đã làm thay đổi nghiêm trọng lượng mưa hàng năm.', 'rainfall, rain, condensation');

-- Thêm flashcards cho Bộ thẻ 4: IT Lập trình & Kiến trúc phần mềm (deck_id = 4)
INSERT INTO flashcards (deck_id, word, phonetic, word_type, meaning, definition, example, example_meaning, synonyms) VALUES
(4, 'Encapsulation', '/ɪnˌkæpsjʊˈleɪʃn/', 'noun', 'Tính đóng gói (OOP)', 'Bundling data and methods that operate on that data within a single unit.', 'Encapsulation protects object state from unintended direct modification.', 'Tính đóng gói bảo vệ trạng thái của đối tượng khỏi việc bị sửa đổi trực tiếp ngoài ý muốn.', 'data hiding, containment'),
(4, 'Polymorphism', '/ˌpɒlɪˈmɔːfɪzəm/', 'noun', 'Tính đa hình (OOP)', 'The ability of different objects to respond to the same message in unique ways.', 'Polymorphism allows our controller to treat different payment providers uniformly.', 'Tính đa hình cho phép bộ điều khiển xử lý đồng nhất nhiều nhà cung cấp thanh toán khác nhau.', 'multi-form execution'),
(4, 'Inheritance', '/ɪnˈherɪtəns/', 'noun', 'Tính kế thừa (OOP)', 'The mechanism of basing an object or class upon another object or class.', 'Inheritance promotes clean code reuse across related domain entities.', 'Tính kế thừa giúp tái sử dụng mã nguồn sạch giữa các thực thể liên quan.', 'derivation, extension'),
(4, 'Refactoring', '/ˌriːˈfæktərɪŋ/', 'noun', 'Tái cấu trúc mã nguồn', 'Restructuring existing code without changing its external functional behavior.', 'Code refactoring makes maintenance easier and prevents technical debt.', 'Tái cấu trúc mã nguồn giúp bảo trì dễ dàng hơn và ngăn ngừa nợ kỹ thuật.', 'code restructuring, cleanup'),
(4, 'Concurrency', '/kənˈkʌrənsi/', 'noun', 'Tính đồng thời, xử lý đa luồng', 'The ability of different parts or units of a program to be executed out-of-order.', 'Java provides high-level concurrency utilities like thread pools and futures.', 'Java cung cấp các tiện ích xử lý đồng thời cấp cao như thread pool và future.', 'parallelism, simultaneous processing'),
(4, 'Asynchronous', '/eɪˈsɪŋkrənəs/', 'adjective', 'Bất đồng bộ', 'Not occurring at the same time; returning immediately before task completion.', 'AJAX enables asynchronous requests between the browser and Servlet backend.', 'AJAX cho phép gửi các yêu cầu bất đồng bộ giữa trình duyệt và Servlet backend.', 'non-blocking, parallel');

-- Thêm flashcards cho Bộ thẻ 5: Giao tiếp Thành ngữ (deck_id = 5)
INSERT INTO flashcards (deck_id, word, phonetic, word_type, meaning, definition, example, example_meaning, synonyms) VALUES
(5, 'Piece of cake', '/piːs əv keɪk/', 'idiom', 'Dễ như ăn bánh, rất dễ dàng', 'Something that is very easy to accomplish or understand.', 'After months of hard practice, the driving test was a piece of cake.', 'Sau nhiều tháng luyện tập chăm chỉ, bài thi sát hạch lái xe dễ như ăn bánh.', 'breeze, childs play, effortless task'),
(5, 'Hit the books', '/hɪt ðə bʊks/', 'idiom', 'Vùi đầu vào học bài', 'To begin studying hard and intensively.', 'Final exams start next Monday, so I need to hit the books tonight.', 'Kỳ thi cuối kỳ bắt đầu vào thứ Hai tới, nên tối nay tôi phải vùi đầu vào học bài.', 'study hard, cram'),
(5, 'Break a leg', '/breɪk ə leɡ/', 'idiom', 'Chúc may mắn! (Thường dùng trước khi biểu diễn/thi cử)', 'Used to wish someone good luck, especially performers or test-takers.', 'You have prepared so well for the presentation today. Break a leg!', 'Bạn đã chuẩn bị rất kỹ cho bài thuyết trình hôm nay rồi. Chúc may mắn nhé!', 'good luck, best wishes'),
(5, 'Cost an arm and a leg', '/kɒst ən ɑːm ənd ə leɡ/', 'idiom', 'Rất đắt đỏ, tốn kém', 'To be extremely expensive.', 'Dining at that five-star restaurant cost an arm and a leg.', 'Bữa ăn tại nhà hàng năm sao đó đắt đỏ khủng khiếp.', 'exorbitant, pricey, expensive'),
(5, 'Under the weather', '/ˈʌndə ðə ˈweðə/', 'idiom', 'Cảm thấy không khỏe, uể oải', 'Slightly unwell or indisposed.', 'I will stay home today because I am feeling a bit under the weather.', 'Hôm nay tôi sẽ ở nhà vì cảm thấy người hơi uể oải, không được khỏe.', 'unwell, sick, indisposed');

-- Cập nhật số lượng thẻ tương ứng cho các bộ thẻ
UPDATE decks d SET card_count = (SELECT COUNT(*) FROM flashcards f WHERE f.deck_id = d.id);

-- Thêm tiến độ học mẫu cho tài khoản học viên (user_id = 2)
INSERT INTO study_progress (user_id, card_id, deck_id, status, rating, review_count) VALUES
(2, 1, 1, 'MASTERED', 3, 5),
(2, 2, 1, 'LEARNING', 2, 2),
(2, 3, 1, 'NEW', 1, 1),
(2, 4, 1, 'NEW', 0, 0),
(2, 9, 2, 'MASTERED', 3, 4),
(2, 10, 2, 'LEARNING', 2, 2);

-- Thêm lịch sử bài thi mẫu
INSERT INTO quiz_results (user_id, deck_id, score, total_questions, time_taken_seconds) VALUES
(2, 1, 7, 8, 45),
(2, 2, 5, 6, 32);
