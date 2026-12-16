SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS notesdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE notesdb;
CREATE TABLE IF NOT EXISTS notes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    content TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO notes (title, content)
SELECT t.title, t.content FROM (
    SELECT 'Ghi chú mẫu 1' AS title, 'Hệ thống baseline ALB + ASG + RDS đang chạy.' AS content
    UNION ALL SELECT 'Ghi chú mẫu 2', 'Dữ liệu được đọc và ghi từ Amazon RDS MySQL.'
    UNION ALL SELECT 'Ghi chú mẫu 3', 'Refresh trang để thấy request được phân phối giữa các EC2.'
) AS t
WHERE NOT EXISTS (SELECT 1 FROM notes);
