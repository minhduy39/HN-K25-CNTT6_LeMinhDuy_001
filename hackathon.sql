CREATE DATABASE hackathon;
USE hackathon;

-- Câu 1: Tạo bảng
CREATE TABLE Creator(
	creator_id VARCHAR(5) NOT NULL PRIMARY KEY,
    creator_name VARCHAR(100) NOT NULL,
    creator_email VARCHAR(100) NOT NULL UNIQUE,
    creator_phone VARCHAR(15) NOT NULL UNIQUE,
    creator_platform VARCHAR(50) NOT NULL
);

CREATE TABLE Studio(
	studio_id VARCHAR(5) NOT NULL PRIMARY KEY,
    studio_name VARCHAR(100) NOT NULL,
    studio_location VARCHAR(100) NOT NULL,
    hourly_price DECIMAL(10,2) NOT NULL,
    studio_status VARCHAR(20) NOT NULL
);

CREATE TABLE LiveSession(
	session_id INT AUTO_INCREMENT PRIMARY KEY,
    creator_id VARCHAR(5) NOT NULL,
    studio_id VARCHAR(5) NOT NULL,
    session_date DATE NOT NULL,
    duraion_hours INT NOT NULL,
    FOREIGN KEY (creator_id) REFERENCES Creator(creator_id),
    FOREIGN KEY (studio_id) REFERENCES Studio(studio_id)
);

CREATE TABLE Payment(
	payment_id INT AUTO_INCREMENT PRIMARY KEY,
    session_id INT NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    FOREIGN KEY (session_id) REFERENCES LiveSession(session_id)
);

-- Câu 2: Chèn dữ liệu
INSERT INTO Creator
VALUES ('CR01', 'Nguyen Van A', 'a@live.com', '0901111111', 'Tiktok' ),
		('CR02', 'Tran Thi B', 'b@live.com', '0902222222', 'Youtube' ),
        ('CR03', 'Le Minh C', 'c@live.com', '0903333333', 'Facebook' ),
        ('CR04', 'Pham Thi D', 'd@live.com', '0904444444', 'Tiktok' ),
        ('CR05', 'Vu Hoang E', 'e@live.com', '0905555555', 'Shopee live' );
        
INSERT INTO Studio
VALUES ('ST01', 'Studio A', 'Ha noi', 20, 'Available'),
		('ST02', 'Studio B', 'HCM', 25, 'Available'),
        ('ST03', 'Studio C', 'Danang', 30, 'Booked'),
        ('ST04', 'Studio D', 'Ha noi', 22, 'Available'),
        ('ST05', 'Studio E', 'Can tho', 18, 'Maintenance');
        
INSERT INTO LiveSession
VALUES (1, 'CR01', 'ST01', '2025-05-01', 3),
		(2, 'CR02', 'ST02', '2025-05-02', 4),
        (3, 'CR03', 'ST03', '2025-05-03', 2),
        (4, 'CR01', 'ST04', '2025-05-04', 5),
        (5, 'CR05', 'ST02', '2025-05-05', 1);
        
INSERT INTO Payment
VALUES (1, 1, 'Cash', 60, '2025-05-01'),
		(2, 2, 'Credit Card', 100, '2025-05-02'),
        (3, 3, 'Bank Transfer', 60, '2025-05-03'),
        (4, 4, 'Credit Card', 110, '2025-05-04'),
        (5, 5, 'Cash', 25, '2025-05-05');
        
-- Câu 3: Cập nhật creator_platform
UPDATE Creator
SET creator_platform = 'Youtube'
WHERE creator_id = 'CR03';

-- Câu 4: cập nhật studio_status và giảm hourly_price
UPDATE Studio
SET studio_status = 'Available' 
WHERE studio_id = 'ST05';

UPDATE Studio
SET hourly_price = hourly_price * 0.9
WHERE studio_id = 'ST05';

-- Câu 5: Xóa payment
DELETE FROM Payment
WHERE payment_method = 'Cash'
AND payment_date < '2025-05-03';

-- Phần 2: Truy vấn dữ liệu cơ bản
-- Câu 6: Liệt kê studio có status = 'Available' và hourly_price > 20
SELECT p.studio_id, p.studio_name, p.studio_location, p.hourly_price, p.studio_status 
FROM Studio p
WHERE studio_status = 'Available' AND hourly_price > 20;

-- Câu 7: Lấy thông tin creator có nền tảng Tiktok
SELECT c.creator_name, c.creator_phone
FROM Creator c
WHERE creator_platform = 'Tiktok';

-- Câu 8: Hiện thị danh sách studio sắp xếp theo giá thuê giảm dần
SELECT s.studio_id, s.studio_name, s.hourly_price
FROM Studio s
ORDER BY hourly_price DESC;

-- Câu 9: Lấy 3 payment đầu tiên có payment_method = 'Credit Card'
SELECT p.payment_id, p.payment_method, p.payment_amount, p.payment_date
FROM Payment p
WHERE payment_method = 'Credit Card'
LIMIT 3;

-- Câu 10: Hiển thị danh sách creator bỏ qua 2 bản ghi đầu và lấy 2 bản ghi tiếp theo	
SELECT c.creator_id, c.creator_name
FROM Creator c
LIMIT 2 
OFFSET 2;

-- Phần 3: Truy vấn dữ liệu nâng cao
-- Câu 1: Hiển thị danh sách livestream gồm session_id, creator_name, studio_name, duration_hours, payment_amount
SELECT l.session_id, c.creator_name, s.studio_name, l.duraion_hours, p.payment_amount
FROM Payment p
JOIN LiveSession l ON p.session_id = l.session_id
JOIN Studio s ON l.studio_id = s.studio_id
JOIN Creator c ON l.creator_id = c.creator_id;

-- Câu 2: Liệt kê tất cả studio và số lần sử dụng kể cả studio chưa tùng đc thuê
SELECT s.studio_id, s.studio_name, l.duraion_hours
FROM Studio s
LEFT JOIN LiveSession l
ON s.studio_id = l.studio_id;

-- Câu 3: Tính tổng doanh thu theo từng payment_method
SELECT payment_method, sum(payment_amount) AS Total
FROM Payment 
GROUP BY payment_method;

-- Câu 4:Thống kê số session của mỗi creator chỉ hiển thị creator có từ 2 ss trở lên
SELECT creator_id, count(session_id) as Count_session
FROM LiveSession
GROUP BY creator_id
HAVING Count_session >= 2;

-- Câu 5: Lấy studio có hourly_price cao hơn mức trung bình của tất cả Studio.
SELECT s.studio_id, s.studio_name
FROM Studio s
WHERE hourly_price > (SELECT AVG (hourly_price) 
FROM Studio);

-- Câu 6: Hiển thị creator_name, creator_email của những creator đã từng livestream tại Studio B
SELECT c.creator_name, c.creator_email
FROM Payment p
JOIN LiveSession l ON p.session_id = l.session_id
JOIN Studio s ON l.studio_id = s.studio_id
JOIN Creator c ON l.creator_id = c.creator_id
WHERE s.studio_name = 'Studio B';

-- Câu 7: Hiển thị báo cáo tổng hợp gồm session_id, creator_name, studio_name, payment_method, paument_amount
SELECT l.session_id, c.creator_name, s.studio_name, p.payment_method, p.payment_amount
FROM Payment p
JOIN LiveSession l ON p.session_id = l.session_id
JOIN Studio s ON l.studio_id = s.studio_id
JOIN Creator c ON l.creator_id = c.creator_id;




