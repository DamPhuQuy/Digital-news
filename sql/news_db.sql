CREATE DATABASE IF NOT EXISTS news_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE news_db;

-- 1. USERS
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    display_name VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    CHECK (role IN ('ADMIN', 'REPORTER'))
) ENGINE = InnoDB;

-- 2. CATEGORIES
CREATE TABLE IF NOT EXISTS categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- 3. ARTICLES
CREATE TABLE IF NOT EXISTS articles (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    author_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    summary VARCHAR(500) NOT NULL DEFAULT '',
    content TEXT NOT NULL,
    image_url VARCHAR(2048),
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    rejection_reason VARCHAR(500),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    published_at DATETIME,
    FOREIGN KEY (author_id) REFERENCES users (id) ON DELETE RESTRICT,
    FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE RESTRICT,
    CHECK (status IN ('DRAFT', 'PENDING', 'PUBLISHED', 'REJECTED'))
) ENGINE = InnoDB;

-- 4. ARTICLE REVIEW EVENTS
CREATE TABLE IF NOT EXISTS article_review_events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    article_id BIGINT NOT NULL,
    actor_id BIGINT NOT NULL,
    from_status VARCHAR(20) NOT NULL,
    to_status VARCHAR(20) NOT NULL,
    occurred_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    reason VARCHAR(500),
    FOREIGN KEY (article_id) REFERENCES articles (id) ON DELETE CASCADE,
    FOREIGN KEY (actor_id) REFERENCES users (id) ON DELETE RESTRICT,
    CHECK (
        (from_status = 'DRAFT' AND to_status = 'PENDING') OR
        (from_status = 'REJECTED' AND to_status = 'PENDING') OR
        (from_status = 'PENDING' AND to_status IN ('PUBLISHED', 'REJECTED')) OR
        (from_status = 'PUBLISHED' AND to_status = 'REJECTED')
    ),
    INDEX idx_article_review_events_chronological (article_id, occurred_at, id)
) ENGINE = InnoDB;

SET NAMES utf8mb4;
START TRANSACTION;

-- Development examples only. Only unchanged public samples from the previous edition qualify for an update.
INSERT IGNORE INTO categories (name) VALUES
    ('Vật liệu vũ trụ'), ('Thiên văn'), ('Thám hiểm Sao Hỏa'), ('Khoa học Trái Đất'),
    ('Giáo dục'), ('Văn hóa'), ('Kinh tế'), ('Thể thao');

INSERT INTO users (id, display_name, email, password_hash, role)
SELECT 910000, 'Ban biên tập demo', 'demo.admin@news.test',
       '$2a$12$vbEyhJqgOBlCaoweZKhFOeF706Pkt04vc9.4zC4SeYguw4tUtVwma', 'ADMIN'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = 910000)
  AND NOT EXISTS (SELECT 1 FROM users WHERE email = 'demo.admin@news.test');

INSERT INTO users (id, display_name, email, password_hash, role)
SELECT 910001, 'Ban biên tập mẫu 1', 'demo.reporter1@news.test',
       '$2a$12$Y03BaYIe0Zs99..YVTEJBuNQCZ.abxA6BTS9AlE60U01wI0KjxBAK', 'REPORTER'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = 910001)
  AND NOT EXISTS (SELECT 1 FROM users WHERE email = 'demo.reporter1@news.test');

INSERT INTO users (id, display_name, email, password_hash, role)
SELECT 910002, 'Ban biên tập mẫu 2', 'demo.reporter2@news.test',
       '$2a$12$zW5ymHdUrxBOIL9aZ37aCeBYtARvbRL8itW1OCSQ/RpoIZg.lNCmC', 'REPORTER'
WHERE NOT EXISTS (SELECT 1 FROM users WHERE id = 910002)
  AND NOT EXISTS (SELECT 1 FROM users WHERE email = 'demo.reporter2@news.test');

-- Stage one edition for both fresh installs and upgrades. Temporary tables are session-local.
DROP TEMPORARY TABLE IF EXISTS news_demo_edition;
CREATE TEMPORARY TABLE news_demo_edition (
    article_id INT PRIMARY KEY, author_id INT NOT NULL, category_id INT NOT NULL,
    title VARCHAR(255) NOT NULL, summary VARCHAR(500) NOT NULL, content TEXT NOT NULL,
    image_url VARCHAR(2048), status VARCHAR(20) NOT NULL, rejection_reason VARCHAR(500),
    prior_hash CHAR(64)
) CHARACTER SET utf8mb4;

INSERT INTO news_demo_edition
SELECT s.article_id, u.id, c.id, s.title, s.summary, s.content, s.image_url,
       s.status, s.rejection_reason, s.prior_hash
FROM (VALUES
    ROW(920001, 910001, 'Vật liệu vũ trụ', 'PUBLISHED', NULL,
        'Mẫu Bennu chứa nhiều thành phần hóa học liên quan đến sự sống',
        'Phân tích mẫu OSIRIS-REx phát hiện 14 amino acid, đủ năm nucleobase và dấu khoáng vật từ nước muối cổ; kết quả không phải bằng chứng có sự sống.',
        'Ngày 29-01-2025, NASA công bố các phân tích chuyên sâu đầu tiên về đá và bụi Bennu do tàu OSIRIS-REx đưa về Trái Đất năm 2023. Hai nghiên cứu đăng trên Nature và Nature Astronomy mô tả hợp chất hữu cơ cùng khoáng vật trong mẫu thu ngoài không gian. Kết quả đáng chú ý là nhiều nguyên liệu hóa học có vai trò trong sinh học trên Trái Đất xuất hiện cùng dấu vết nước muối cổ. Đây không phải phát hiện sinh vật hay hóa thạch; nhóm nghiên cứu đang khảo sát điều kiện hóa học có thể tồn tại trước khi sự sống xuất hiện.\n\n'
        'Các nhà khoa học tìm thấy 14 trong số 20 amino acid mà sự sống Trái Đất dùng để tạo protein, cùng đủ năm nucleobase tham gia lưu trữ và truyền thông tin trong DNA và RNA. Mẫu cũng chứa lượng amoniac cao và formaldehyde; trong điều kiện thích hợp, hai chất có thể phản ứng tạo phân tử phức tạp hơn. Việc phát hiện những thành phần này không chứng minh chúng từng tạo thành protein hay vật liệu di truyền trên Bennu. Các hợp chất tương tự từng xuất hiện trong thiên thạch, nhưng mẫu thu trực tiếp giúp giảm biến đổi và nhiễm bẩn sau khi rơi xuống Trái Đất.\n\n'
        'Phân tích khoáng vật nhận diện 11 loại muối, gồm calcite, halite và sylvite, được hình thành khi nước mặn bay hơi trong thời gian dài. Một số khoáng vật như trona lần đầu được thấy trong mẫu ngoài Trái Đất. Các muối là bằng chứng về nước muối cổ có thể tạo môi trường để phân tử tương tác, không cho thấy từng có đại dương với sự sống. Nhóm còn ghi nhận amino acid có hai dạng ảnh gương với tỷ lệ tương đương; sinh vật Trái Đất chủ yếu sử dụng dạng trái, nên nguyên nhân sự sống ưu tiên dạng đó vẫn là câu hỏi mở.\n\n'
        'Các kết quả củng cố khả năng tiểu hành tinh mang nguyên liệu tiền sinh học đi khắp Hệ Mặt Trời sơ khai, nhưng không xác định nơi sự sống bắt đầu hay cách hóa học chuyển thành sinh vật. Bennu là tiểu hành tinh giàu carbon, có nguồn gốc từ một thiên thể lớn hơn đã vỡ trong quá khứ. Nghiên cứu tiếp tục tập trung vào sự ưu tiên amino acid dạng trái và cách hợp chất kết hợp thành cấu trúc tự duy trì.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/news-release/nasas-asteroid-bennu-sample-reveals-mix-of-lifes-ingredients/
https://www.nature.com/articles/s41550-024-02472-9
Ảnh: NASA/James Tralie
https://www.nasa.gov/wp-content/uploads/2025/01/jason2large.jpg
https://www.nasa.gov/nasa-brand-center/images-and-media/',
        '/assets/news/bennu-vial.jpg',
        '1f3031d968fecd94711c26d70241f9abff145a52685ab148deccb5f2eb9669d4'),
    ROW(920002, 910001, 'Vật liệu vũ trụ', 'PUBLISHED', NULL,
        'Phosphate trong mẫu Bennu gợi ý lịch sử biến đổi bởi nước',
        'Khoáng phosphate giàu magiê và natri chưa thấy qua quan sát từ xa làm tăng khả năng Bennu bắt nguồn từ một thiên thể từng có nước; giả thuyết còn cần kiểm chứng.',
        'Ngày 26-06-2024, NASA công bố phân tích ban đầu về mẫu Bennu trên tạp chí Meteoritics & Planetary Science. Nhóm OSIRIS-REx phát hiện phosphate magiê-natri, khoáng chất không được nhận diện qua dữ liệu viễn thám khi tàu còn ở tiểu hành tinh. Phát hiện cho thấy đo vật liệu trực tiếp trong phòng thí nghiệm có thể tìm ra thành phần nhỏ hoặc hiếm mà quan sát từ xa bỏ sót. NASA xem phosphate là manh mối về lịch sử có nước, chưa phải bằng chứng Bennu từng là một thế giới đại dương.\n\n'
        'Mẫu có khối lượng 121,6 gram, được OSIRIS-REx đưa về Trái Đất năm 2023. Bụi Bennu giàu carbon, nitơ và hợp chất hữu cơ; mẫu chủ yếu gồm khoáng sét, đặc biệt là serpentine. Trên Trái Đất, serpentine thường xuất hiện khi đá tương tác với nước ở các sống núi giữa đại dương. So sánh này mô tả quá trình địa hóa tương tự, không có nghĩa Bennu có môi trường hay địa hình như đáy biển Trái Đất. Nhóm cũng ghi nhận các khoáng chất có thể hình thành trong quá trình nước tác động lên đá.\n\n'
        'Phosphate hòa tan trong nước là điểm bất ngờ vì phosphate tham gia vào hóa sinh của mọi dạng sống đã biết. NASA cho biết phosphate Bennu có độ tinh khiết và kích thước hạt nổi bật so với vật liệu thiên thạch từng khảo sát. Một loại phosphate tương tự đã xuất hiện trong mẫu Ryugu do sứ mệnh Hayabusa2 của Nhật Bản mang về năm 2020, nhưng mẫu Bennu có đặc điểm riêng. Các hạt giúp đặt câu hỏi về cách nước tập trung phốt pho và natri trong thiên thể mẹ, chứ không chứng minh có phản ứng sinh học.\n\n'
        'Dù từng chịu tác động của nước, Bennu vẫn được xem là tiểu hành tinh hóa học nguyên thủy, với tỷ lệ nguyên tố gần Mặt Trời. Hai nhận định này có thể cùng đúng: một phần vật liệu đã biến đổi mà không xóa hết dấu tích ban đầu. Giả thuyết Bennu tách ra từ thiên thể nhỏ từng có nước cần thêm phân tích; khoáng vật chưa cho biết lượng nước, thời gian tồn tại hay quy mô môi trường cổ. Giá trị hiện tại của phát hiện là bổ sung bằng chứng địa hóa và tạo cơ sở đối chiếu mẫu Bennu với Ryugu, thiên thạch và đá Trái Đất.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/missions/osiris-rex/surprising-phosphate-finding-in-nasas-osiris-rex-asteroid-sample/
https://doi.org/10.1111/maps.14227
Ảnh: NASA/James Tralie
https://www.nasa.gov/wp-content/uploads/2025/01/jason2large.jpg
https://www.nasa.gov/nasa-brand-center/images-and-media/',
        '/assets/news/bennu-vial.jpg',
        'a3cfa5fc98f8b88740218b0632aa75dd43bfe19a0b2c7f55271093135478f40e'),
    ROW(920003, 910001, 'Vật liệu vũ trụ', 'PUBLISHED', NULL,
        'Mẫu Bennu lưu dấu vật chất tiền Mặt Trời và biến đổi do nước',
        'Ba nghiên cứu năm 2025 truy nguồn bụi sao, vật chất liên sao và khoáng chất bị nước cùng vi thiên thạch biến đổi trong lịch sử thiên thể mẹ Bennu.',
        'Ngày 22-08-2025, NASA công bố ba nghiên cứu về mẫu Bennu do OSIRIS-REx thu năm 2020. Phân tích cho thấy vật liệu gồm bụi hình thành trong Hệ Mặt Trời, chất hữu cơ có thể hình thành giữa các sao và hạt bụi có trước Mặt Trời. Bennu hiện là mảnh vỡ của một tiểu hành tinh mẹ lớn hơn, bị phá hủy trong vành đai giữa Sao Hỏa và Sao Mộc. Vì vậy, mẫu ghi lại nguồn gốc đa dạng của nguyên liệu và các biến đổi xảy ra sau khi chúng tập hợp.\n\n'
        'Một nhóm truy nguồn vật chất bằng các đặc tính hóa học và đồng vị. Họ nhận diện bụi sao cổ hơn Hệ Mặt Trời, chất hữu cơ có khả năng hình thành trong không gian liên sao và khoáng vật nhiệt độ cao hình thành gần Mặt Trời. Các thành phần ấy được vận chuyển tới vùng hình thành thiên thể mẹ của Bennu. Một số hạt hiếm sống sót qua phản ứng do nhiệt và nước, rồi qua vụ va chạm tạo ra Bennu. So sánh với Ryugu và thiên thạch nguyên thủy cho thấy các điểm tương đồng, nhưng khác biệt giữa mẫu cũng gợi ý vật liệu trong Hệ Mặt Trời sơ khai có thể không trộn đều.\n\n'
        'Nước đã biến đổi phần lớn vật chất. Theo nhóm nghiên cứu, băng tích tụ cùng bụi trong thiên thể mẹ rồi tan chảy; nước phản ứng với chất rắn, khiến khoáng vật hình thành, hòa tan và tái kết tinh. NASA cho biết khoảng 80% mẫu gồm khoáng chất chứa nước. Tỷ lệ đó mô tả thành phần khoáng vật hiện có, không phải lượng nước lỏng tự do ngày nay. Dấu vết cho phép các nhà khoa học giải thích vì sao vật liệu cổ vẫn mang bằng chứng của biến đổi hóa học mạnh sau khi kết tụ.\n\n'
        'Các nhà nghiên cứu còn phát hiện hố va chạm cực nhỏ và vệt vật chất từng nóng chảy trên bề mặt hạt, dấu hiệu vi thiên thạch bắn phá Bennu. Cùng với gió Mặt Trời, va chạm tạo nên phong hóa không gian; Bennu không có khí quyển để che chắn. Những dấu vết cho thấy quá trình tác động bề mặt có thể diễn ra nhanh hơn một số dự đoán trước đây, song mức độ áp dụng cho tiểu hành tinh khác cần nghiên cứu. Mẫu đem về cho phép khảo sát bề mặt chi tiết hơn quan sát từ xa.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/missions/osiris-rex/nasas-bennu-samples-reveal-complex-origins-dramatic-transformation/',
        NULL,
        '2ff42c3e4beeb07e8449f0fcd8e00a63bf57e7848cd0002b7298df83d30f2ca7'),
    ROW(920004, 910001, 'Vật liệu vũ trụ', 'PUBLISHED', NULL,
        'Đường sinh học và vật liệu hữu cơ lạ trong mẫu Bennu',
        'Các nghiên cứu công bố tháng 12 phát hiện ribose, glucose, vật liệu hữu cơ dạng keo và lượng bụi siêu tân tinh đáng chú ý trong mẫu tiểu hành tinh.',
        'Ngày 02-12-2025, NASA giới thiệu ba nghiên cứu mới về mẫu Bennu do OSIRIS-REx mang về. Các bài báo trên Nature Geoscience và Nature Astronomy báo cáo đường có vai trò sinh học, một chất hữu cơ dạng keo chưa từng thấy trong vật liệu không gian và lượng bụi từ siêu tân tinh cao bất ngờ. Đây là các dấu hiệu hóa học trong mẫu, không phải tế bào, hóa thạch hay bằng chứng sự sống từng tồn tại trên Bennu.\n\n'
        'Nhóm do Yoshihiro Furukawa thuộc Đại học Tohoku dẫn đầu tìm thấy ribose, đường năm carbon, và glucose, đường sáu carbon. Glucose lần đầu được phát hiện trong mẫu ngoài Trái Đất. Ribose là thành phần cấu trúc của RNA; trước đó mẫu Bennu đã có đủ năm nucleobase dùng trong DNA và RNA cùng phosphate. Cùng với những phát hiện trước về amino acid và acid carboxylic, kết quả cho thấy nhiều khối hóa học liên quan đến sinh học hiện diện trong vật liệu sơ khai. Tuy vậy, nguyên liệu không cho biết RNA hay sinh vật đã thực sự hình thành.\n\n'
        'Nhóm không tìm thấy deoxyribose dù có ribose, kết quả có thể hỗ trợ giả thuyết “thế giới RNA”. Đây vẫn là giả thuyết nguồn gốc sự sống; mẫu không cho biết Trái Đất cổ đã chọn RNA như thế nào. Ribose từng được tìm thấy trong thiên thạch, nhưng mẫu Bennu thu và bảo quản có kiểm soát giúp giảm bất định do nhiễm bẩn sau khi rơi xuống Trái Đất.\n\n'
        'Nghiên cứu thứ hai mô tả vật liệu giàu nitơ và oxy, ban đầu mềm rồi hóa cứng, có cấu trúc giống polymer. Nhóm cho rằng chất này hình thành khi tiểu hành tinh mẹ còn trẻ và ấm lên; carbamate tạo từ amoniac và carbon dioxide có thể phản ứng tiếp thành chuỗi phân tử phức tạp. Tên gọi “keo vũ trụ” chỉ là so sánh về tính chất. Những phân tử này có thể cung cấp tiền chất cho hóa học tiền sinh học, nhưng chưa chứng minh được vai trò thực tế trong sự sống. Nghiên cứu thứ ba ghi nhận lượng bụi có nguồn gốc siêu tân tinh nhiều hơn dự kiến.\n\n'
        'Các phát hiện kết nối vật chất từ nhiều môi trường với lịch sử nhiệt và nước của Bennu. Chúng giúp kiểm nghiệm mô hình về cách nguyên liệu đến Trái Đất sơ khai. Còn phải xác định độ phổ biến và độ bền của chúng ở các tiểu hành tinh khác.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/missions/osiris-rex/sugars-gum-stardust-found-in-nasas-asteroid-bennu-samples/',
        NULL,
        'bc4b04e3f2d7339d9716af64b69f190e3f150947e08a34076f6bf9288dc0055d'),
    ROW(920005, 910001, 'Thiên văn', 'PUBLISHED', NULL,
        'Webb phát hiện ứng viên hành tinh nhẹ quanh sao TWA 7',
        'Nguồn hồng ngoại nằm trong khe đĩa bụi TWA 7 có khối lượng ước tính gần Sao Thổ; cần quan sát tiếp để xác nhận đó là hành tinh.',
        'Ngày 25-06-2025, nhóm thiên văn công bố trên Nature nguồn hồng ngoại mờ trong đĩa bụi quanh sao trẻ TWA 7, cách Trái Đất khoảng 111 năm ánh sáng. Tín hiệu được ghi bằng thiết bị MIRI của kính James Webb, cách sao khoảng 50 lần khoảng cách Trái Đất–Mặt Trời. Nhóm xem đây là ứng viên hành tinh có khối lượng gần Sao Thổ. Nếu xác nhận, nó sẽ là hành tinh đầu tiên Webb trực tiếp ghi hình và vật thể nhẹ nhất được phát hiện bằng kỹ thuật chụp trực tiếp ngoài Hệ Mặt Trời; cả hai kết luận hiện vẫn có điều kiện.\n\n'
        'Coronagraph của MIRI che bớt ánh sáng sao để tìm nguồn mờ gần TWA 7. Nhóm đối chiếu với thiết bị SPHERE trên Kính thiên văn Rất Lớn thuộc Đài thiên văn Nam Âu. Trong ảnh ghép, dữ liệu SPHERE thể hiện đĩa bụi màu xanh, MIRI màu cam; một điểm cam xa là sao nền. Nhóm loại trừ khả năng tín hiệu chính là vật thể thuộc Hệ Mặt Trời tình cờ nằm cùng hướng nhìn.\n\n'
        'Nguồn nằm trong một khe của một trong ba vòng bụi từng quan sát quanh TWA 7. Độ sáng, màu và vị trí phù hợp với mô hình một hành tinh trẻ, lạnh. Phân tích ước tính khối lượng khoảng 0,3 lần Sao Mộc, gần 100 lần khối lượng Trái Đất hay một lần Sao Thổ; nhiệt độ khoảng 47 độ C. Đây là suy luận từ tín hiệu hồng ngoại, không phải phép cân trực tiếp. Vị trí trong khe gợi ý tương tác nhưng chưa chứng minh hành tinh tạo ra khe đó.\n\n'
        'Bằng chứng hướng về hành tinh, song nhóm chưa loại bỏ hoàn toàn khả năng đây là thiên hà nền. Vật thể chưa được xác nhận độc lập qua chuyển động quỹ đạo, nên cách gọi thận trọng là ứng viên TWA 7 b. Nếu các quan sát tiếp theo củng cố nhận dạng, đây sẽ là cơ hội kiểm tra giả thuyết hành tinh tạo vòng và khoảng trống trong đĩa bụi. \n\n'
        'TWA 7 là sao lùn đỏ khoảng 6,4 triệu năm tuổi thuộc liên kết TW Hydrae; đĩa hướng gần đối diện đường nhìn từ Trái Đất nên thuận lợi cho quan sát. Nhóm cần dữ liệu bổ sung để xác nhận nguồn có liên kết với sao. Hiện kết quả thể hiện khả năng Webb tìm vật thể mờ và tạo mục tiêu để kiểm chứng mô hình hình thành hành tinh.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/missions/webb/likely-saturn-mass-planet-imaged-by-nasa-webb-is-lightest-ever-seen/',
        NULL,
        '80115fc808a1defc59acd9dc4d1d9743b6125c7c490d81a61197b5ffb5ce02ae'),
    ROW(920006, 910001, 'Thiên văn', 'PUBLISHED', NULL,
        'Webb chụp trực tiếp các hành tinh khổng lồ và nhận diện CO₂',
        'Ảnh hồng ngoại hệ HR 8799 cùng dấu vết carbon dioxide giúp củng cố mô hình hình thành lõi trước; dữ liệu cũng bao gồm 51 Eridani b.',
        'Ngày 17-03-2025, NASA công bố ảnh hồng ngoại trực tiếp nhiều hành tinh khí khổng lồ trong hệ HR 8799 bằng kính James Webb. Hệ sao trẻ cách Trái Đất khoảng 130 năm ánh sáng, với bốn hành tinh khổng lồ đã biết. Dữ liệu mới cho thấy carbon dioxide trong khí quyển cả bốn hành tinh. Nhóm cho rằng thành phần này là bằng chứng mạnh ủng hộ quá trình bồi tụ lõi: vật chất rắn tích tụ trước rồi hút khí từ đĩa quanh sao. Đây là diễn giải về quá trình hình thành, không phải quan sát trực tiếp thời điểm các hành tinh ra đời.\n\n'
        'Camera cận hồng ngoại NIRCam dùng coronagraph chặn ánh sáng sao chủ, vốn sáng hơn hành tinh hàng nghìn lần. Nhóm phân tích ánh sáng hồng ngoại do hành tinh phát ra; phân tử hấp thụ ở các dải riêng tạo dấu phổ nhận diện được. Phổ HR 8799 e cho thấy carbon dioxide và carbon monoxide. Ảnh trực tiếp bổ sung thông tin vị trí và thành phần khí.\n\n'
        'HR 8799 còn trẻ, khoảng 30 triệu năm tuổi, nên các hành tinh vẫn nóng và phát ra nhiều hồng ngoại. Việc phát hiện carbon dioxide ở cả bốn hành tinh cho thấy khí quyển có tỷ lệ nguyên tố nặng như carbon, oxy và sắt đáng kể. Nhóm dùng thành phần này để lập luận các hành tinh có thể hình thành qua bồi tụ lõi, tương tự cách các hành tinh khổng lồ trong Hệ Mặt Trời được cho là ra đời. Cơ chế khác là bất ổn định đĩa, khi khí nguội và co cụm trực tiếp. Kết quả nghiêng về một mô hình nhưng chưa giải quyết hết sự đa dạng của các hệ hành tinh.\n\n'
        'Nhóm còn quan sát 51 Eridani b, hành tinh trẻ cách Trái Đất khoảng 97 năm ánh sáng. Nó quay quanh sao ở khoảng cách 890 triệu dặm, gần quỹ đạo Sao Thổ. NASA đưa hệ này vào nghiên cứu, nhưng kết quả carbon dioxide và suy luận hình thành tập trung vào HR 8799; không thể mặc định thành phần ấy đã được xác nhận ở 51 Eridani b.\n\n'
        'Webb có thể dùng ảnh trực tiếp để khảo sát khí quyển, nhưng kỹ thuật này chỉ phù hợp với một số hệ. Rất ít ngoại hành tinh được chụp trực tiếp vì ánh sao lấn át. Cần quan sát thêm để kiểm tra mô hình hình thành và phân biệt hành tinh với sao lùn nâu.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/missions/webb/nasas-webb-images-young-giant-exoplanets-detects-carbon-dioxide/',
        NULL,
        '64723cc3765542fd0cc1b18b637b194e97b3020124e2399c248363ea6b5a13d2'),
    ROW(920007, 910002, 'Thám hiểm Sao Hỏa', 'PUBLISHED', NULL,
        'Mẫu đá Cheyava Falls có dấu hiệu hóa học cần kiểm chứng',
        'Perseverance tìm thấy các khoáng vật và cấu trúc có thể liên quan đến vi sinh vật cổ, nhưng dữ liệu hiện có chưa chứng minh sự sống từng tồn tại trên Sao Hỏa.',
        'Trong thông cáo ngày 10-09-2025, NASA cho biết mẫu Sapphire Canyon do xe tự hành Perseverance lấy từ đá Cheyava Falls có dấu hiệu tiềm năng sinh học. Mẫu nằm trong hệ tầng Bright Angel, ở thung lũng Neretva Vallis, lòng sông cổ từng dẫn nước vào miệng hố Jezero. NASA gọi đây là ứng viên cần kiểm tra, không phải bằng chứng đã xác nhận sự sống.\n\n'
        'Các đốm nhỏ giống đốm da báo trên đá đỏ thu hút chú ý. PIXL phân tích thành phần nguyên tố, còn SHERLOC dò khoáng vật và hợp chất hữu cơ bằng quang phổ. Ảnh độ phân giải cao cho thấy các vùng ranh giới phản ứng; nhóm gọi chúng là “đốm da báo”. Chúng chứa vivianite, phosphate sắt ngậm nước, và greigite, sulfide sắt. Trên Trái Đất, vivianite thường xuất hiện trong trầm tích, đầm lầy than bùn và gần vật chất hữu cơ phân hủy; một số vi sinh vật cũng tạo greigite.\n\n'
        'Bối cảnh địa chất khiến dấu hiệu đáng quan tâm nhưng vẫn cho phép cách giải thích khác. NASA cho biết đá trầm tích Bright Angel gồm đất sét và bùn mịn, có khả năng lưu giữ dấu tích sinh học; thiết bị còn nhận ra carbon hữu cơ, lưu huỳnh, sắt bị oxy hóa và phốt pho. Tuy vậy, các nguyên tố và khoáng vật này cũng có thể hình thành qua phản ứng phi sinh học. Hình thái giống cấu trúc do sinh vật tạo ra chưa xác định được cơ chế.\n\n'
        'Theo định nghĩa NASA, dấu hiệu tiềm năng sinh học là chất hoặc cấu trúc có thể bắt nguồn từ sinh vật, nhưng cần thêm dữ liệu trước khi kết luận có hay không có sự sống. Nghiên cứu được bình duyệt và đăng trên Nature; NASA nói dữ liệu được công bố để giới khoa học kiểm tra, xác nhận hoặc bác bỏ cách diễn giải sinh học. Như vậy, kết quả dựa trên nhiều phép đo về thành phần và cấu trúc, không chỉ ảnh màu của tảng đá.\n\n'
        'Mẫu Sapphire Canyon vẫn ở Sao Hỏa trong ống kín do Perseverance thu thập. NASA cần một chương trình đưa mẫu về nếu muốn dùng các phòng thí nghiệm trên Trái Đất, nơi có thể thực hiện phép đo tinh vi hơn thiết bị trên xe. Kết quả năm 2025 làm tăng giá trị khoa học của mẫu và đặt ra giả thuyết đáng kiểm tra; nó chưa trả lời Sao Hỏa từng có sự sống hay không.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/news-release/nasa-says-mars-rover-discovered-potential-biosignature-last-year/
https://www.nature.com/articles/s41586-025-09413-0',
        NULL,
        '66460a7ad306c6e2409e54a9eb7de713b9133e09ad7eccf40779b227726d8e83'),
    ROW(920008, 910002, 'Thám hiểm Sao Hỏa', 'PUBLISHED', NULL,
        'NASA nghiên cứu song song hai cách hạ cánh để lấy mẫu Sao Hỏa',
        'Kế hoạch công bố tháng 1-2025 so sánh hệ thống dùng cần cẩu bay đã thử nghiệm với phương án tận dụng năng lực thương mại mới.',
        'Ngày 07-01-2025, NASA thông báo sẽ nghiên cứu song song hai kiến trúc hạ cánh cho Mars Sample Return, chương trình dự kiến đưa các ống đá và trầm tích do Perseverance thu thập về Trái Đất. Cơ quan nói cách làm này tạo cạnh tranh giữa thiết kế, khuyến khích cải tiến và có thể tiết kiệm chi phí, thời gian. Đây là giai đoạn hình thành phương án; NASA dự kiến chọn một hướng duy nhất sau đánh giá, chưa phê duyệt chuyến bay hay ngày phóng.\n\n'
        'Phương án thứ nhất dùng thiết kế “sky crane” đưa tàu qua khí quyển và hạ tải trọng xuống bề mặt, từng được thử nghiệm với Curiosity và Perseverance. Phương án thứ hai xem xét năng lực thương mại mới để chuyển tải trọng xuống Sao Hỏa. Thông cáo không nêu nhà cung cấp, cấu hình hoàn chỉnh hoặc mức giá cho hướng thương mại.\n\n'
        'Cả hai thiết kế đều cần nền tảng hạ cánh mang một xe cất cánh Sao Hỏa cỡ nhỏ. Xe sẽ đưa lên quỹ đạo một thùng chứa 30 ống mẫu; một tàu đang chờ tiếp nhận chúng để trở về Trái Đất. NASA cũng thiết kế lại hệ thống nạp mẫu để giảm bụi bám ngoài thùng, nhằm đơn giản hóa việc đáp ứng quy định bảo vệ hành tinh. Mẫu phải được giữ kín và kiểm soát khi quay về để hạn chế nguy cơ làm nhiễm bẩn môi trường.\n\n'
        'NASA dự kiến thay pin mặt trời bằng nguồn điện đồng vị phóng xạ, cung cấp điện và nhiệt qua mùa bão bụi. Bụi làm giảm ánh sáng tới bề mặt, nên nguồn điện này bớt phụ thuộc vào việc giữ tấm pin sạch. Thông cáo không khẳng định một phương án đã vượt trội.\n\n'
        'Quyết định được đưa ra sau khi NASA nhận 11 nghiên cứu từ giới khoa học và ngành công nghiệp vào tháng 9-2024. Nhóm rà soát chiến lược được giao đánh giá kiến trúc cùng ước tính chi phí, lịch trình; NASA khi đó dự kiến xác nhận chương trình và thiết kế trong nửa sau năm 2026. Việc đưa mẫu về có thể giúp nghiên cứu địa chất, khí hậu cổ và khả năng Sao Hỏa từng thích hợp cho sự sống bằng thiết bị phòng thí nghiệm. Nhưng lợi ích đó phụ thuộc lựa chọn cuối cùng và nguồn lực thực tế; thông báo tháng 1 chỉ đặt ra hướng nghiên cứu.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/news-release/nasa-to-explore-two-landing-options-for-returning-samples-from-mars/',
        NULL,
        '277273a717f72ca145907be247f91431b6c106729dc95d2a45df87ab6d31cb52'),
    ROW(920009, 910002, 'Thám hiểm Sao Hỏa', 'PUBLISHED', NULL,
        'Perseverance mài tảng đá Kenmore để xem cấu trúc bên dưới',
        'Đợt khảo sát ngày 3-6-2025 làm lộ mặt đá rộng 5 cm; dữ liệu cho thấy đất sét chứa nước và fenspat, dù thao tác gặp đá rung và vỡ vụn.',
        'Ngày 03-06-2025, Perseverance mài một ô rộng khoảng 5 cm trên tảng đá Kenmore, thổi vụn đá ra rồi khảo sát phần bên trong vừa lộ. NASA tường thuật hoạt động ngày 25-06-2025 và gọi Kenmore là tảng đá thứ 30 xe kiểm tra sâu theo cách này. Mục đích là xuyên qua lớp bụi và phong hóa có thể che thành phần, lịch sử của đá. Mặt phẳng mài cũng giúp thiết bị đặt gần vùng cần đo.\n\n'
        'Thao tác gặp khó khăn. Kenmore trông như có thể mài và lấy lõi nếu kết quả phù hợp, nhưng đá rung mạnh và các mảnh nhỏ bong ra khi mũi mài tiếp xúc. Xe chỉ mài đủ sâu để phân tích tiếp. Vẻ ngoài không cho biết chính xác độ cứng hay độ gắn kết của đá; mỗi lần tiếp xúc phải cân nhắc giá trị khoa học và nguy cơ gây hỏng mẫu hoặc thiết bị.\n\n'
        'Sau khi mài, Dust Removal Tool dạng khí (gDRT) phun nitơ để đẩy bụi và vụn khỏi bề mặt. Theo NASA, áp suất xung khoảng 83 kilopascal; mỗi thao tác dùng năm xung, một để thông hệ thống và bốn để làm sạch. Cách này tránh đưa chất bẩn từ chổi lên đá. Đến khi bài viết đăng, thiết bị đã phun 169 lần từ lúc Perseverance hạ cánh ở Jezero và còn khoảng 800 xung trong bình.\n\n'
        'Ảnh cận cảnh WATSON được ghép với phép đo SuperCam trên cột buồm. SuperCam bắn các xung laser và phân tích ánh sáng từ vật liệu bị làm bay hơi; nó cũng đo ánh sáng khả kiến, hồng ngoại phản xạ trên ô mài. Phần bụi bên cạnh cho thấy khoáng sét chứa nước dưới dạng hydroxyl gắn với sắt và magiê. Nhóm còn nhận diện fenspat, nhóm khoáng silicat phổ biến trong đá vỏ hành tinh. Các phép đo bổ sung cho nhau khi mô tả thành phần.\n\n'
        'Kenmore không phải lõi đá được đưa về Trái Đất; kết quả hiện tại đến từ phân tích tại chỗ. Dữ liệu giúp nhóm khảo sát thành phần và lựa chọn điểm lấy mẫu, nhưng không cung cấp mọi chi tiết có thể đo trong phòng thí nghiệm. Hoạt động mài cũng không tự xác định tuổi đá hay môi trường hình thành. Giá trị của nó là cho thấy lớp trong khác bề mặt phong hóa ra sao và bổ sung dữ liệu về địa chất vành Jezero. NASA không tuyên bố tìm dấu hiệu sinh học ở Kenmore.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/missions/mars-2020-perseverance/perseverance-rover/nasas-perseverance-rover-scours-mars-for-science/
https://mars.nasa.gov/mars2020/spacecraft/rover/arm/',
        NULL,
        'aacb051c2541789d30a2730ea21741780bf813c39758bdcc0a988832c93bcb1e'),
    ROW(920010, 910002, 'Khoa học Trái Đất', 'PUBLISHED', NULL,
        'La Niña làm chậm mức tăng mực biển toàn cầu trong năm 2025',
        'NASA đo mức tăng 0,08 cm trong năm 2025, thấp hơn mức 0,59 cm năm trước; nước mưa dồn vào lưu vực Amazon góp phần tạo dao động tạm thời.',
        'Trong phân tích công bố ngày 29-01-2026, NASA ước tính mực nước biển trung bình toàn cầu tăng 0,08 cm năm 2025, thấp hơn 0,59 cm năm 2024. Cơ quan quy phần lớn khác biệt cho La Niña kéo dài trong phần lớn năm. Mức tăng nhỏ của một năm không có nghĩa mực biển ngừng tăng hay đảo chiều: đây là dao động ngắn hạn chồng lên xu hướng nhiều thập kỷ và phản ánh trao đổi nước giữa đại dương với đất liền.\n\n'
        'La Niña làm mát vùng đông Thái Bình Dương, thường gắn với mưa nhiều hơn ở Nam Mỹ. Năm 2025, mưa đưa lượng nước lớn hơn bình thường vào lưu vực Amazon. Khi nước tạm thời ở lại trên đất, lượng nước trong đại dương và mực biển trung bình thấp hơn. NASA lưu ý tác động này chỉ tạm thời: nước lưu vực cuối cùng chảy về biển trong khi các quá trình dài hạn tiếp tục làm mực biển tăng.\n\n'
        'Hai yếu tố làm mực biển tăng dài hạn là nước biển nở ra khi ấm lên và nước từ sông băng, các tảng băng trên đất liền tan rồi chảy ra biển. NASA cho biết đại dương vẫn ấm kỷ lục trong năm 2025 và băng tiếp tục mất khối lượng. Mưa ở Amazon bù trừ một phần mức tăng trong phép tính năm; nó không xóa bỏ lượng nước do băng tan hoặc sự giãn nở nhiệt.\n\n'
        'Để tính trung bình năm 2025, nhóm dùng Sentinel-6 Michael Freilich, vệ tinh tham chiếu hiện hành cho đo mực biển. Nhóm cũng xem dữ liệu GRACE-FO, cặp vệ tinh đo thay đổi trọng lực để theo dõi nước lỏng và băng trên đất liền. Cao độ vệ tinh cho bức tranh bao quát, còn phép đo trọng lực giúp giải thích nước đã dịch chuyển đi đâu.\n\n'
        'Từ đầu thập niên 1990, tốc độ tăng dài hạn khoảng 0,44 cm mỗi năm; mức năm 2025 thấp hơn chuẩn đó. NASA cho biết tốc độ tăng trong hơn ba thập kỷ đã tăng hơn gấp đôi, dù các năm La Niña thường có mức tăng thấp hơn. Chuỗi dài giúp phân biệt dao động từng năm với xu hướng nền, nhưng một số liệu toàn cầu không dự báo chính xác mực nước ở từng bờ biển. Nguy cơ địa phương còn phụ thuộc địa hình và điều kiện ven bờ.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/earth/nasa-analysis-shows-la-nina-limited-sea-level-rise-in-2025/
https://sealevel.nasa.gov/
Ảnh: NASA
https://www.nasa.gov/earth/nasa-analysis-shows-la-nina-limited-sea-level-rise-in-2025/
https://www.nasa.gov/nasa-brand-center/images-and-media/',
        '/assets/news/atlantic-la-nina.jpg',
        '344703f1ca228911b2849032dc69d6e34e7441db79dbd0cdd4eaec2b6cc8a8d3'),
    ROW(920011, 910002, 'Khoa học Trái Đất', 'PUBLISHED', NULL,
        'Năm 2025 gần ngang nhiệt độ năm 2023 trong phân tích NASA',
        'NASA ghi nhận nhiệt độ trung bình cao hơn 1,19°C so với mốc 1951–1980; năm 2024 vẫn là năm nóng nhất kể từ khi có hồ sơ năm 1880.',
        'Ngày 14-01-2026, NASA công bố nhiệt độ bề mặt trung bình toàn cầu năm 2025 cao hơn trung bình giai đoạn 1951–1980 là 1,19°C. Năm này mát hơn năm 2024, năm nóng nhất trong hồ sơ từ 1880, nhưng cao hơn năm 2023 trong phạm vi sai số. Do sai số chồng lấp, NASA xem hai năm 2025 và 2023 về thực chất ngang nhau; thứ hạng không nên được hiểu là phép đo chính xác tuyệt đối đến từng phần trăm độ.\n\n'
        'Viện Nghiên cứu Không gian Goddard của NASA tổng hợp nhiệt độ không khí từ hơn 25.000 trạm khí tượng, số đo mặt biển từ tàu và phao, cùng dữ liệu các trạm nghiên cứu ở Nam Cực. Nhóm xử lý thay đổi về mạng lưới trạm theo thời gian và hiệu chỉnh ảnh hưởng đô thị, nơi bề mặt xây dựng có thể khiến số đo cao hơn vùng xung quanh. Những bước này giúp so sánh dữ liệu quan trắc không đồng đều qua nhiều thập kỷ.\n\n'
        'Mốc 1951–1980 là chuẩn quy chiếu trong bộ dữ liệu NASA; mức 1,19°C được tính so với trung bình giai đoạn đó, không phải một năm riêng lẻ. Đây là giá trị toàn cầu, không có nghĩa mọi nơi đều ấm lên đúng 1,19°C. Nhiệt độ từng vùng, từng mùa khác nhau. Chỉ số đặt năm 2025 trong chuỗi lịch sử dài, nhưng không thay thế phân tích khu vực hay dự báo thời tiết.\n\n'
        'NASA cho biết NOAA, Berkeley Earth, Hadley Centre thuộc Cơ quan Khí tượng Anh và Copernicus Climate Change Service đều xếp năm 2025 là năm nóng thứ ba trong hồ sơ của họ. Các nhóm dùng phần lớn dữ liệu quan trắc tương tự nhưng có phương pháp và mô hình riêng. Sự tương đồng củng cố bức tranh nóng lên kéo dài; khác biệt về giá trị hoặc thứ hạng có thể đến từ cách xử lý và chuẩn được chọn. Vì vậy không nên gộp các bộ dữ liệu thành một phép đo duy nhất.\n\n'
        'Kết quả năm 2025 cần được xem cùng mức kỷ lục của năm 2024 và xu hướng nhiều thập kỷ, thay vì coi một năm giảm nhẹ là đảo chiều. Nhiệt độ toàn cầu dao động qua từng năm; chuỗi dài hữu ích hơn để nhận diện hướng nền. NASA cung cấp toàn bộ dữ liệu bề mặt và phương pháp phân tích để người khác kiểm tra.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/news-release/nasa-releases-global-temperature-data/
https://data.giss.nasa.gov/gistemp/',
        NULL,
        '0fa1c297a6ddef476a08228ad79469d4cf1489152a941f95a36eb8a6f4563f6b'),
    ROW(920012, 910002, 'Vật liệu vũ trụ', 'PUBLISHED', NULL,
        'OSIRIS-REx mang 121,6 gram vật liệu Bennu về Trái Đất',
        'NASA công bố khối lượng mẫu ngày 15-2-2024: gấp hơn hai lần mục tiêu 60 gram, sau khi nhóm xử lý lấy được phần vật liệu còn kẹt trong đầu thu TAGSAM.',
        'Ngày 15-02-2024, NASA công bố tổng khối lượng mẫu Bennu do OSIRIS-REx đưa về là 121,6 gram. Viên nang hạ cánh xuống sa mạc Utah ngày 24-09-2023; đây là lần đầu NASA mang vật liệu từ tiểu hành tinh về Trái Đất. Khối lượng cuối cùng gấp hơn hai lần yêu cầu tối thiểu 60 gram để hoàn thành mục tiêu khoa học. NASA gọi đây là mẫu tiểu hành tinh lớn nhất từng được thu thập ngoài không gian.\n\n'
        'Phần vật liệu được cân qua nhiều bước. Tháng 10-2023, nhóm xử lý tại Trung tâm Vũ trụ Johnson thu đá và bụi từ hộp chứa đầu TAGSAM, rồi lấy phần có thể tiếp cận qua nắp mylar của đầu thu. Họ đã vượt 60 gram trước khi mở hoàn toàn cơ cấu. Tuy nhiên, hai chốt cứng khiến quá trình tháo đầu TAGSAM tạm dừng cuối tháng 10. Do cần giữ mẫu sạch và tránh làm thất lạc hạt nhỏ, nhóm phải thao tác chậm bằng dụng cụ phù hợp.\n\n'
        'Sau khi kỹ sư chế tạo và thử công cụ mới, nhóm gỡ được chốt vào tháng 1-2024 và tháo xong đầu thu. Lần đổ phần còn lại thu được 51,2 gram; trước đó đã cân 70,3 gram, chưa kể các hạt phụ thu ngoài lần đổ chính. Tổng cộng là 121,6 gram. Như vậy, phần tăng thêm đến từ vật liệu còn kẹt trong đầu TAGSAM, không phải một lượt lấy mẫu mới sau khi tàu trở về.\n\n'
        'NASA dự kiến giữ ít nhất 70% mẫu tại Johnson để nghiên cứu lâu dài, kể cả cho các thế hệ sau. Hơn 200 nhà khoa học trong nhóm sứ mệnh, gồm các nhà nghiên cứu Hoa Kỳ và đối tác Nhật Bản, Canada, sẽ khảo sát đặc tính vật liệu. NASA dự tính công bố danh mục để cộng đồng khoa học có thể gửi yêu cầu. \n\n'
        'Mẫu Bennu được đưa về trong điều kiện kiểm soát, giúp phòng thí nghiệm đo thành phần và cấu trúc tinh vi hơn thiết bị trên tàu. Tuy vậy, khối lượng lớn không bảo đảm mọi câu hỏi được giải đáp; phân bổ phải cân bằng nghiên cứu hiện tại với lưu giữ cho kỹ thuật tương lai. Con số 121,6 gram là tổng vật liệu rời NASA xác nhận sau xử lý, không phải khối lượng của đầu thu hay viên nang. Thông báo tháng 2 cập nhật kết quả cân và kế hoạch bảo quản, chưa công bố phát hiện hóa học về Bennu.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/blogs/osiris-rex/2024/02/15/nasa-announces-osiris-rex-bulk-sample-mass/
https://science.nasa.gov/mission/osiris-rex/osiris-rex-faq/
Ảnh: NASA/Keegan Barber
https://www.nasa.gov/image-article/osiris-rex-sample-return-capsule-lands-in-the-utah-desert/
https://www.nasa.gov/nasa-brand-center/images-and-media/',
        '/assets/news/bennu-capsule.jpg',
        'a20d31f5bb7842380014105a0ffab8fd66d398cfe5680939c0e37e657902f566'),
    ROW(920013, 910001, 'Thiên văn', 'DRAFT', NULL,
        'Bản nháp: Quan sát tiếp theo của Webb',
        'Đang tổng hợp dữ liệu về các ngoại hành tinh.',
        'Kính Webb đã ghi nhận một nguồn sáng trong đĩa bụi quanh ngôi sao trẻ TWA 7. Nhóm nghiên cứu ước tính khối lượng của vật thể xấp xỉ Sao Thổ. Các quan sát tiếp theo sẽ giúp kiểm tra liệu đây có phải một hành tinh hay không.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/missions/webb/likely-saturn-mass-planet-imaged-by-nasa-webb-is-lightest-ever-seen/',
        NULL,
        NULL),
    ROW(920014, 910002, 'Vật liệu vũ trụ', 'DRAFT', NULL,
        'Bản nháp: Các hạt bụi cổ trong mẫu Bennu',
        'Các phân tích mới truy tìm nguồn gốc của những hạt vật chất trong cùng một mẫu.',
        'Vật liệu từ Bennu có cả những hạt bụi hình thành trước Hệ Mặt Trời. Nhóm nghiên cứu so sánh các hạt để tìm dấu vết của nước và của quá trình biến đổi vật chất qua thời gian.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/missions/osiris-rex/nasas-bennu-samples-reveal-complex-origins-dramatic-transformation/',
        NULL,
        NULL),
    ROW(920015, 910001, 'Vật liệu vũ trụ', 'PENDING', NULL,
        'Chờ duyệt: Mẫu Bennu dưới kính hiển vi',
        'Bài mô tả các phép đo đang được nhóm biên tập kiểm tra.',
        'Bản tin mẫu tóm lược việc phát hiện phosphate giàu natri trong mẫu Bennu và giả thuyết mẫu có lịch sử tương tác với nước. Đây là một hướng giải thích cần nghiên cứu thêm; bài được giữ ở trạng thái chờ duyệt.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/missions/osiris-rex/surprising-phosphate-finding-in-nasas-osiris-rex-asteroid-sample/',
        NULL,
        NULL),
    ROW(920016, 910002, 'Khoa học Trái Đất', 'PENDING', NULL,
        'Chờ duyệt: NASA đối chiếu nhiệt độ toàn cầu năm 2025 và 2023',
        'Ước tính cho hai năm nằm trong cùng biên độ sai số.',
        'Bản tin mẫu về phép đo nhiệt độ toàn cầu của NASA: năm 2025 thấp hơn 2024, nhưng gần năm 2023 trong biên độ sai số. Bài được giữ ở trạng thái chờ duyệt.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/news-release/nasa-releases-global-temperature-data/',
        NULL,
        NULL),
    ROW(920017, 910001, 'Thiên văn', 'REJECTED', 'Bản mẫu minh họa: cần bổ sung nguồn và dẫn chứng trước khi gửi lại.',
        'Bị trả lại: Bản tin ngoại hành tinh',
        'Bản mẫu trạng thái trả lại để người viết chỉnh sửa.',
        'Bản tin mẫu về ứng viên hành tinh TWA 7 b của Webb. Trạng thái trả lại chỉ là dữ liệu mẫu của tài khoản demo; đây không phải sự kiện kiểm duyệt thực.\n\n'
        'Nguồn tham khảo: https://science.nasa.gov/missions/webb/likely-saturn-mass-planet-imaged-by-nasa-webb-is-lightest-ever-seen/',
        NULL,
        NULL),
    ROW(920018, 910002, 'Thám hiểm Sao Hỏa', 'REJECTED', 'Bản mẫu minh họa: cần xác minh số liệu và làm rõ phạm vi kết luận.',
        'Bị trả lại: Bản tin thăm dò Sao Hỏa',
        'Bản mẫu trạng thái trả lại để người viết chỉnh sửa.',
        'Bản tin mẫu về mẫu Sapphire Canyon do Perseverance thu thập. Dấu hiệu tiềm năng sinh học cần được kiểm chứng thêm. Trạng thái trả lại chỉ là dữ liệu mẫu của tài khoản demo; đây không phải sự kiện kiểm duyệt thực.\n\n'
        'Nguồn tham khảo: https://www.nasa.gov/news-release/nasa-says-mars-rover-discovered-potential-biosignature-last-year/',
        NULL,
        NULL),
    ROW(921001, 910001, 'Giáo dục', 'PUBLISHED', NULL,
        'Phổ điểm tốt nghiệp THPT 2025: Toán có 513 điểm 10, tiếng Anh có 141',
        'Bộ Giáo dục và Đào tạo công bố phổ điểm kỳ thi năm 2025 ngày 15/7; số điểm tuyệt đối khác biệt rõ giữa Toán, tiếng Anh và Ngữ văn.',
        'Ngày 15/7/2025, Bộ Giáo dục và Đào tạo tổ chức hội nghị công bố phổ điểm kỳ thi tốt nghiệp THPT. Cục Quản lý chất lượng cho biết kết quả cá nhân sẽ được công bố lúc 8 giờ ngày 16/7; hội nghị cung cấp bức tranh phân bố theo môn, không phải điểm tra cứu từng thí sinh. Thí sinh xem điểm trên hệ thống của Bộ hoặc trang sở giáo dục địa phương. Phân biệt hai mốc này giúp tránh nhầm dữ liệu tổng hợp với kết quả cá nhân khi các trường xét tuyển.\n\n'
        'Toán có hơn 1,12 triệu thí sinh dự thi và 513 bài đạt điểm 10; năm 2024 môn này không có điểm tuyệt đối. Ngữ văn năm nay cũng không có điểm 10, so với hai bài năm trước. Tiếng Anh có điểm trung bình 5,38 và 141 điểm 10; Hà Nội cùng Thành phố Hồ Chí Minh có nhiều điểm tuyệt đối môn này nhất. Đây là số liệu Bộ công bố tại hội nghị. Chúng cho thấy kết quả khác nhau giữa môn, nhưng số bài điểm 10 không đủ đo độ khó hay năng lực cả nhóm; cần đọc cùng phân bố điểm và số người dự thi.\n\n'
        'Kỳ thi 2025 là kỳ thi đầu tiên theo Chương trình giáo dục phổ thông 2018. Lịch Bộ hướng dẫn từ tháng 3 gồm ngày làm thủ tục 25/6, hai ngày thi chính 26–27/6 và ngày dự phòng 28/6. Thí sinh được chọn môn, nên quy mô dự thi từng môn không giống nhau. Bộ cho biết phổ điểm phục vụ xét tốt nghiệp, tuyển sinh đại học và điều chỉnh chính sách; đại diện Bộ đánh giá các chỉ số trung bình, trung vị và độ lệch tương thích. Đây là nhận định của cơ quan quản lý, chưa phải nghiên cứu độc lập đo tác động chương trình mới.\n\n'
        'Phổ điểm giúp rà soát đề và theo dõi khác biệt giữa môn, nhưng chưa giải thích nguyên nhân. Đánh giá tiến bộ cần xét thêm đầu vào, điều kiện dạy học, lựa chọn môn và nhóm học sinh. Tuyển sinh còn phụ thuộc ngưỡng đầu vào, quy đổi giữa phương thức và tiêu chí từng trường; phổ điểm quốc gia không dự báo chắc cơ hội cá nhân. Điều đáng theo dõi là cách ngành giáo dục dùng dữ liệu để điều chỉnh dạy học, thay vì chỉ so sánh thứ hạng địa phương.\n\n'
        'Nguồn tham khảo: https://vqa.moet.gov.vn/vi/news/tin-tuc-su-kien/hoi-nghi-thong-tin-pho-diem-ky-thi-tot-nghiep-thpt-nam-2025-211.html
https://vqa.moet.gov.vn/vi/news/tin-tuc-su-kien/huong-dan-tra-cuu-va-danh-sach-cac-trang-tra-cuu-diem-thi-tot-nghiep-thpt-nam-2025-210.html
https://vqa.moet.gov.vn/vi/news/tin-tuc-su-kien/huong-dan-to-chuc-ky-thi-tot-nghiep-trung-hoc-pho-thong-nam-2025-178.html
Ảnh: Phat14082005; ảnh được cắt từ bản gốc bởi Psypherium; CC BY-SA 4.0, qua Wikimedia Commons. Ảnh tư liệu lớp học tại Việt Nam, chụp ngày 21/4/2022.
https://commons.wikimedia.org/wiki/File:Classroom_in_Vietnam_(cropped).jpg
https://creativecommons.org/licenses/by-sa/4.0/',
        '/assets/news/classroom-vietnam.jpg',
        NULL),
    ROW(921002, 910002, 'Giáo dục', 'PUBLISHED', NULL,
        'UNESCO đề nghị cập nhật khung pháp lý bảo vệ quyền học tập',
        'Báo cáo UNESCO ra mắt ngày 9/12/2025 rà soát 25 năm tiến triển và chỉ ra khoảng cách giữa các cam kết pháp lý cũ với những thách thức đang định hình việc học.',
        'Ngày 9/12/2025, nhân Ngày Nhân quyền và dịp 65 năm Công ước UNESCO năm 1960 chống phân biệt đối xử trong giáo dục, UNESCO ra mắt báo cáo “Quyền được học: tiến trình, hiện tại và hướng đi tương lai”. Tài liệu rà soát 25 năm thực hiện quyền giáo dục, xem xét liệu bảo đảm hiện có còn đáp ứng trước thay đổi về công nghệ, khí hậu, xung đột và dịch chuyển dân cư. Đây là tổng hợp chính sách và khung pháp lý, không phải bảng xếp hạng giáo dục hay phép đo mới về chất lượng ở từng nước.\n\n'
        'Báo cáo ghi nhận tiến triển trong tiếp cận giáo dục tiểu học, mở rộng học tập chính quy và sự thừa nhận rộng hơn về học tập suốt đời. Nền tảng quy phạm được củng cố qua các thỏa thuận gần đây, gồm Khung hành động Marrakech, Tuyên bố Tashkent và khuyến nghị về giáo dục vì hòa bình, nhân quyền, phát triển bền vững. Tuy vậy, tiếp cận rộng hơn chưa bảo đảm mọi nhóm đều được học bình đẳng, an toàn và có chất lượng. UNESCO chú ý tới cộng đồng dễ bị tổn thương hoặc bị gạt ra ngoài lề.\n\n'
        'Các chủ đề gồm số hóa, trí tuệ nhân tạo, biến đổi khí hậu, di cư, xung đột và thay đổi nhân khẩu học. UNESCO cho rằng chúng đang làm đổi môi trường học và đặt ra câu hỏi về bảo vệ quyền. Phân tích sử dụng nhiều nguồn, tham vấn và công việc trước đó, gồm HerAtlas, công cụ theo dõi luật và chính sách về quyền của phụ nữ và trẻ em gái. Vì vậy, kết luận dựa trên khung quốc tế và thực hành ở nhiều cấp; chúng không thay thế đánh giá từng hệ thống quốc gia.\n\n'
        'Báo cáo nêu khoảng cách giữa thách thức mới và các điều ước quốc tế cốt lõi, phần lớn hình thành từ thập niên 1960. UNESCO đề xuất thảo luận để củng cố khung bảo vệ, đồng thời giữ nguyên tắc không phân biệt đối xử, trách nhiệm nhà nước và tiêu chuẩn chất lượng; sự kiện chưa thông qua điều ước mới. Với Việt Nam, tài liệu gợi mở câu hỏi về tiếp cận số, công bằng vùng miền, giáo dục hòa nhập và học tập suốt đời, nhưng không kết luận riêng về kết quả trong nước. Định hướng chỉ thành thay đổi thực tế khi được chuyển thành chính sách, nguồn lực và cơ chế giám sát cụ thể.\n\n'
        'Nguồn tham khảo: https://www.unesco.org/en/articles/new-unesco-report-calls-renewed-commitment-right-education
https://unesdoc.unesco.org/in/rest/annotationSVC/DownloadWatermarkedAttachment/attach_import_0bdafabb-3191-4f60-9b2e-ae52f2769554?_=396613eng.pdf',
        NULL,
        NULL),
    ROW(921003, 910001, 'Văn hóa', 'PUBLISHED', NULL,
        'Tranh dân gian Đông Hồ vào danh sách di sản cần bảo vệ khẩn cấp của UNESCO',
        'Ngày 9/12/2025, Ủy ban liên chính phủ UNESCO ghi danh nghề làm tranh Đông Hồ vào Danh sách di sản văn hóa phi vật thể cần bảo vệ khẩn cấp, dựa trên hồ sơ về nguy cơ đứt gãy truyền nghề.',
        'Ngày 9/12/2025, tại kỳ họp lần thứ 20, Ủy ban liên chính phủ UNESCO ghi danh nghề làm tranh khắc gỗ dân gian Đông Hồ vào Danh sách di sản văn hóa phi vật thể cần bảo vệ khẩn cấp. Việc này công nhận giá trị thực hành, đồng thời cho thấy cần biện pháp duy trì nghề. Ghi danh không có nghĩa nghề đã được phục hồi: danh sách dành cho di sản đang cần hành động bảo vệ.\n\n'
        'Hồ sơ mô tả tranh Đông Hồ là tranh màu in từ ván khắc, gắn với một làng thuộc tỉnh Bắc Ninh. Đề tài thường là thờ cúng, lịch sử, đời sống và phong cảnh. Người làm phác mẫu, khắc ván, chuẩn bị màu tự nhiên rồi in từng lớp; nét đen được in cuối. Giấy quét bột điệp tạo bề mặt riêng. Di sản gồm tri thức về nguyên liệu, thứ tự in, kỹ năng khắc và truyền nghề, không chỉ hình ảnh hoàn thiện. Một số kỹ năng cần nhiều năm đào luyện và được truyền trực tiếp trong gia đình.\n\n'
        'Ủy ban cho biết hồ sơ ghi nhận chỉ còn một số ít gia đình duy trì nghề. Số người có tay nghề và sống bằng nghề giảm do ít người trẻ quan tâm, sinh kế nghệ nhân khó khăn và tranh ít được dùng trong lễ truyền thống. Ván in thường là vật gia truyền. Kế hoạch bảo vệ có bảy mục tiêu: đào tạo nghề, kiểm kê, đổi mới thiết kế, mở rộng thị trường, cải thiện nguồn nguyên liệu và cung cấp đồ bảo hộ. Ủy ban ghi nhận cộng đồng tham gia lập hồ sơ, đồng thời khuyến khích đưa di sản vào giáo dục chính quy và không chính quy.\n\n'
        'Đây là mục tiêu trong hồ sơ, chưa chứng minh đã có kinh phí, lớp học hay kết quả sau ghi danh. Việt Nam đưa nghề vào kiểm kê di sản văn hóa phi vật thể quốc gia năm 2012; kiểm kê do Viện Văn hóa Nghệ thuật quốc gia Việt Nam quản lý cũng có yếu tố này từ năm 2015. Ghi danh quốc tế tạo thêm cam kết, nhưng việc bảo vệ cần cơ quan và cộng đồng trong nước thực hiện. Có thể theo dõi tiến độ qua số người học giữ được kỹ năng, sinh kế nghệ nhân, nguồn nguyên liệu và việc tranh còn hiện diện trong đời sống. Quảng bá sẽ không đủ nếu vai trò người thực hành và truyền nghề bị thu hẹp.\n\n'
        'Nguồn tham khảo: https://ich.unesco.org/en/Decisions/20.COM/7.a.1
https://ich.unesco.org/en/lists?country%5B%5D=00234&display1=inscriptionID&multinational=3&text=
https://icd.gov.vn/nghe-lam-tranh-dan-gian-dong-ho-di-san-van-hoa-phi-vat-the-thu-17-cua-viet-nam-duoc-unesco-ghi-danh/',
        NULL,
        NULL),
    ROW(921004, 910002, 'Kinh tế', 'PUBLISHED', NULL,
        'World Bank đưa năng suất và hạ tầng vào trọng tâm hợp tác mới với Việt Nam',
        'Khung hợp tác 2027–2032 được Hội đồng Ngân hàng Thế giới thảo luận ngày 8/12, tập trung vào năng suất, hạ tầng chất lượng và khả năng chống chịu xanh; văn bản chưa công bố quy mô vốn cam kết.',
        'Ngày 8/12/2026, Hội đồng Giám đốc Điều hành Nhóm Ngân hàng Thế giới thảo luận Khung Đối tác Quốc gia mới với Việt Nam giai đoạn tài khóa 2027–2032. Tổ chức này mô tả đây là định hướng hỗ trợ chặng tiếp theo trong mục tiêu trở thành nước thu nhập cao vào năm 2045. Khung được đặt trong bối cảnh Việt Nam triển khai kế hoạch phát triển kinh tế – xã hội 2026–2030, cùng chương trình cải cách thể chế và đầu tư công.\n\n'
        'Ba hướng ưu tiên được nêu. Hướng thứ nhất là cải thiện nền tảng tăng trưởng dựa trên năng suất: quản trị tài khóa, môi trường kinh doanh, thị trường vốn, khả năng tiếp nhận công nghệ của doanh nghiệp trong nước và liên kết chuỗi cung ứng. Hướng thứ hai tập trung vào giao thông, đô thị, điện và lưới điện, cùng quản lý đầu tư công hiệu quả hơn. Hướng thứ ba gồm thích ứng khí hậu, an ninh nguồn nước, nông nghiệp bền vững, bảo vệ môi trường và sản xuất sạch hơn.\n\n'
        'Số liệu của Cục Thống kê cho thấy những ưu tiên đó gắn với bối cảnh kinh tế hiện tại, nhưng chưa thể dùng để đo tác động của khung mới. GDP quý III được ước tăng 9,95% so với cùng kỳ, chín tháng tăng 9,01%. Công nghiệp và xây dựng đóng góp hơn một nửa mức tăng giá trị tăng thêm quý III. Chín tháng, xuất khẩu hàng hóa tăng 24,5%, trong khi nhập khẩu tăng 36,7%; cán cân hàng hóa thâm hụt 19,42 tỷ USD. Tháng 9 có thặng dư 1,27 tỷ USD, nhưng chưa đảo chiều mức lũy kế. Số liệu cho thấy thương mại mở rộng cùng phụ thuộc đáng kể vào đầu vào nhập khẩu.\n\n'
        'Khung quy tụ Ngân hàng Thế giới, Tổ chức Tài chính Quốc tế và Cơ quan Bảo lãnh Đầu tư Đa phương. Thông báo đề cập tư vấn chính sách, tài trợ công và tư, cùng công cụ giảm thiểu rủi ro. Tuy nhiên, chưa có tổng vốn, danh sách dự án, lịch giải ngân hay chỉ tiêu việc làm. Có thể xác nhận hướng ưu tiên và cách phối hợp dự kiến; mức hỗ trợ thực tế còn tùy thiết kế dự án, quyết định tài chính và tiến độ triển khai. Mục tiêu giúp doanh nghiệp nội địa tiếp cận vốn là mục tiêu chính sách, không phải bảo đảm rằng doanh nghiệp sẽ vay dễ hơn.\n\n'
        'Nguồn tham khảo: https://www.worldbank.org/en/news/press-release/2026/12/08/world-bank-group-board-discusses-new-partnership-framework-with-viet-nam
https://www.nso.gov.vn/en/data-and-statistics/2026/11/report-socio-economic-performance-in-the-third-quarter-and-the-nine-months-of-2026/',
        NULL,
        NULL),
    ROW(921005, 910001, 'Thể thao', 'PUBLISHED', NULL,
        'Việt Nam khép lại FIFA ASEAN Cup ở vị trí thứ tư sau trận thua Malaysia',
        'Bàn duy nhất của Fergus Tierney ở phút 62 giúp Malaysia thắng 1-0 trong trận tranh hạng ba ngày 5/10; Việt Nam kết thúc giải với vị trí thứ tư. Ảnh tư liệu ghi lại lễ mừng chức vô địch ASEAN Championship 2024.',
        'Ngày 5/10/2026 tại Jakarta, Việt Nam thua Malaysia 0-1 ở trận tranh hạng ba Division 1 của FIFA ASEAN Cup và xếp thứ tư. Bàn duy nhất đến ở phút 62: tiền đạo vào sân thay người Fergus Tierney nhận bóng ngoài vòng cấm rồi sút qua thủ môn Lê Giang Patrik. FIFA và Liên đoàn Bóng đá Việt Nam cùng xác nhận tỷ số, người ghi bàn và thứ hạng. Đây là trận tranh hạng ba, không phải chung kết; Indonesia sau đó thắng Thái Lan để đoạt chức vô địch nhánh đấu.\n\n'
        'Malaysia đã gây sức ép trước bàn thắng. FIFA cho biết Bergson buộc Lê Giang cứu thua hai lần trong hiệp một. Sau khi Tierney lập công, Việt Nam dâng cao và tưởng như được hưởng phạt đền ở phút 73 khi Văn Đô ngã trong vòng cấm. Trọng tài xem VAR rồi hủy quyết định. Phút 82, một pha bóng chạm tay khác cũng được kiểm tra; trọng tài không cho Việt Nam hưởng phạt đền. Các quyết định không đổi tỷ số, và Việt Nam tiếp tục tìm bàn gỡ.\n\n'
        'Việt Nam có cơ hội cuối trận. Cú sút của Bùi Hoàng Việt Anh ở phút 90 đi thẳng vào thủ môn Malaysia; Thành Long đưa bóng vọt xà trong phút bù giờ thứ ba. Đội tiếp tục tấn công nhưng không ghi bàn. VFF cho biết một số cầu thủ thiếu thể lực hoặc chấn thương sau lịch thi đấu dày. Đây là thông tin từ liên đoàn, chưa đủ để xác định nguyên nhân thất bại. Trên sân, Malaysia chuyển một cơ hội thành bàn, còn Việt Nam không tận dụng được các pha ép sân cuối trận.\n\n'
        'Kết quả khép lại giải khu vực đầu tiên mang tên FIFA ASEAN Cup của Việt Nam. Đội qua vòng bảng để tranh hạng ba nhưng kết thúc sau Malaysia. VFF xem giải là dịp tích lũy kinh nghiệm trước các thử thách tiếp theo, gồm Asian Cup dự kiến năm sau; đây là định hướng của liên đoàn, không phải phép đo mức tiến bộ. Một trận không đủ để đánh giá toàn bộ giải hay chiều sâu đội hình. Những điểm có thể rà soát là thể lực, khả năng tạo cơ hội rõ và khâu dứt điểm khi bị dẫn. Cần đối chiếu với các trận khác trước khi quy nguyên nhân cho một khía cạnh riêng lẻ.\n\n'
        'Nguồn tham khảo: https://www.fifa.com/en/tournaments/mens/asean-cup/2026/articles/malaysia-vietnam-bronze-final-report-highlights-quotes
https://en.vff.org.vn/vietnam-team-finishes-fourth-at-the-fifa-asean-cup-2026/
Ảnh: Sao Thể Thao / Wikimedia Commons, CC BY-SA 3.0. Ảnh tư liệu: tuyển Việt Nam ăn mừng chức vô địch ASEAN Championship 2024; không phải ảnh trận tranh hạng ba năm 2026.
https://commons.wikimedia.org/wiki/File:Vietnam_celebrating_2024_ASEAN_Championship_title.png
https://creativecommons.org/licenses/by-sa/3.0/',
        '/assets/news/vietnam-asean-celebration-2024.png',
        NULL),
    ROW(921006, 910002, 'Thể thao', 'PUBLISHED', NULL,
        'Đội bóng đá bãi biển Việt Nam dừng bước sau ba trận toàn thua ở Asian Cup',
        'Thất bại 2-5 trước Afghanistan ngày 23/11 khép lại vòng bảng của Việt Nam tại AFC Beach Soccer Asian Cup 2026; đội không có điểm và lỡ tứ kết.',
        'Ngày 23/11/2026 tại Phang Nga, Việt Nam thua Afghanistan 2-5 ở lượt cuối bảng B AFC Beach Soccer Asian Cup. AFC ghi nhận Afghanistan dẫn 3-0 trước khi Hồ Quốc Hưng rút ngắn cách biệt ở phút 17. Ahmad Nazir nâng tỷ số lên 4-1 phút 29, Trần Ngọc Bảo đáp trả một phút sau, còn Hidayatullah Qureshi ghi bàn cuối ở phút 34. Liên đoàn Bóng đá Việt Nam xác nhận thất bại khép lại chiến dịch vòng bảng. Ngày 23 là ngày trận đấu; bài tường thuật của VFF đăng sau đó.\n\n'
        'Đây là trận thua thứ ba của Việt Nam, khiến đội không có điểm và lỡ tứ kết. Trước Afghanistan, đội thua Lebanon 4-7 ngày 19/11 và Iran 2-10 ngày 21/11. VFF xác nhận thành tích ba trận toàn thua. Các tỷ số cho thấy Việt Nam gặp khó trước những đối thủ ghi nhiều bàn, nhưng không tự cho biết đội tiến bộ hay sa sút so với lần dự trước. AFC cho biết đây mới là lần thứ ba Việt Nam góp mặt ở vòng chung kết và đội đang tìm chiến thắng đầu tiên tại giải.\n\n'
        'Afghanistan tạo lợi thế từ sớm. Mohammad Akbar mở tỷ số phút thứ ba sau đường bóng bổng của Ramez Farooq; ba phút sau, thủ môn Mohammad Eshaq ghi bàn bằng cú vô-lê từ phần sân nhà. Farooq nâng cách biệt phút 15. Việt Nam phản ứng khi Quốc Hưng ghi bàn từ quả phạt góc của Ngô Tấn Tài, rồi Ngọc Bảo ghi thêm sau bàn thứ tư của Afghanistan. AFC nói một số cơ hội tiếp theo bị Eshaq cản phá hoặc dội xà. Việt Nam tạo được tình huống nguy hiểm, nhưng không duy trì đủ nhịp tấn công để xóa cách biệt đầu trận.\n\n'
        'Giải diễn ra từ 18 đến 28/11 tại sân Ban Nam Khem Beach Arena, theo lịch AFC. Iran sau đó vô địch; đội này thắng cả ba trận bảng B và ghi 26 bàn, theo AFC. Đây là tương phản về hiệu suất trong cùng bảng, không phải thước đo trực tiếp cho trận Việt Nam gặp Afghanistan. Các tường thuật chưa cung cấp số liệu về kiểm soát bóng, cú sút hay lỗi phòng ngự của Việt Nam. Vì vậy, kết luận chắc chắn chỉ là đội không giành điểm và không vào tứ kết. Muốn xác định nguyên nhân, cần đánh giá kỹ thuật sâu hơn thay vì gán thất bại cho một yếu tố chưa được kiểm chứng.\n\n'
        'Nguồn tham khảo: https://www.the-afc.com/en/national/afc_beach_soccer_asian_cup.html/news/group-b-vietnam-2-5-afghanistan
https://en.vff.org.vn/vietnam-beach-soccer-team-end-group-stage-campaign-with-defeat-to-afghanistan/
https://www.the-afc.com/en/national/afc_beach_soccer_asian_cup.html/news/group-b-vietnam-2-10-ir-iran
https://www.the-afc.com/en/national/afc_beach_soccer_asian_cup.html/news/group-b-lebanon-7-4-vietnam
https://assets.the-afc.com/2026_AFC_Beach_Soccer_Asian_Cup/Download/261125_BSAC26_Match-Schedule.pdf',
        NULL,
        NULL)
) AS s(article_id, author_id, category_name, status, rejection_reason, title, summary, content, image_url, prior_hash)
JOIN users u ON u.id = s.author_id AND u.role = 'REPORTER'
JOIN categories c ON c.name = s.category_name
WHERE ((u.id = 910001 AND u.email = 'demo.reporter1@news.test' AND BINARY u.password_hash = '$2a$12$Y03BaYIe0Zs99..YVTEJBuNQCZ.abxA6BTS9AlE60U01wI0KjxBAK' AND u.display_name = 'Ban biên tập mẫu 1')
    OR (u.id = 910002 AND u.email = 'demo.reporter2@news.test' AND BINARY u.password_hash = '$2a$12$zW5ymHdUrxBOIL9aZ37aCeBYtARvbRL8itW1OCSQ/RpoIZg.lNCmC' AND u.display_name = 'Ban biên tập mẫu 2'));

-- Fingerprints are from the previous published edition. JSON preserves case, spaces and NULL.
UPDATE articles a
JOIN news_demo_edition s ON s.article_id = a.id AND s.author_id = a.author_id AND s.category_id = a.category_id
SET a.title = s.title, a.summary = s.summary, a.content = s.content, a.image_url = s.image_url
WHERE s.prior_hash IS NOT NULL AND a.status = 'PUBLISHED' AND a.rejection_reason IS NULL
  AND a.created_at = a.published_at
  AND SHA2(CAST(JSON_ARRAY(a.title, a.summary, a.content, a.image_url) AS CHAR CHARACTER SET utf8mb4), 256) = s.prior_hash
  AND NOT EXISTS (SELECT 1 FROM article_review_events e WHERE e.article_id = a.id);

INSERT INTO articles (id, author_id, category_id, title, summary, content, image_url, status, rejection_reason, created_at, published_at)
SELECT s.article_id, s.author_id, s.category_id, s.title, s.summary, s.content, s.image_url, s.status,
       s.rejection_reason, CURRENT_TIMESTAMP, IF(s.status = 'PUBLISHED', CURRENT_TIMESTAMP, NULL)
FROM news_demo_edition s
WHERE NOT EXISTS (SELECT 1 FROM articles a WHERE a.id = s.article_id);

DROP TEMPORARY TABLE news_demo_edition;
COMMIT;
