create schema kha1;
set search_path to kha1;
CREATE TABLE book (
                      book_id SERIAL PRIMARY KEY,
                      title VARCHAR(255),
                      author VARCHAR(100),
                      genre VARCHAR(50),
                      price DECIMAL(10,2),
                      description TEXT,
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO book (title, author, genre, price, description)
VALUES
    ('Đắc Nhân Tâm', 'Dale Carnegie', 'Kỹ năng sống', 120000, 'Cuốn sách kinh điển về giao tiếp và ứng xử.'),
    ('Tuổi Trẻ Đáng Giá Bao Nhiêu', 'Rosie Nguyễn', 'Truyền cảm hứng', 95000, 'Hành trình khám phá bản thân và sống có ý nghĩa.'),
    ('Harry Potter và Hòn Đá Phù Thủy', 'J.K. Rowling', 'Fantasy', 150000, 'Phần đầu tiên trong loạt truyện Harry Potter.'),
    ('Nhà Giả Kim', 'Paulo Coelho', 'Triết lý sống', 110000, 'Câu chuyện về hành trình theo đuổi giấc mơ.'),
    ('Sapiens: Lược Sử Loài Người', 'Yuval Noah Harari', 'Lịch sử', 180000, 'Khám phá lịch sử tiến hóa của loài người.');

--1.Tạo các chỉ mục phù hợp để tối ưu truy vấn sau:
SELECT * FROM book WHERE author ILIKE '%Rowling%';
SELECT * FROM book WHERE genre = 'Fantasy';
--2.So sánh thời gian truy vấn trước và sau khi tạo Index (dùng EXPLAIN ANALYZE)
EXPLAIN ANALYZE
SELECT * FROM book
WHERE author ILIKE '%Rowling%';
-- Seq Scan on book  (cost=0.00..11.00 rows=1 width=912) (actual time=0.743..0.748 rows=1.00 loops=1)
--   Filter: ((author)::text ~~* '%Rowling%'::text)
--   Rows Removed by Filter: 4
--   Buffers: shared hit=1 dirtied=1
-- Planning:
--   Buffers: shared hit=2
-- Planning Time: 0.113 ms
-- Execution Time: 0.764 ms

EXPLAIN ANALYZE
SELECT * FROM book WHERE genre = 'Fantasy';
-- Seq Scan on book  (cost=0.00..1.06 rows=1 width=912) (actual time=0.017..0.018 rows=1.00 loops=1)
--   Filter: ((genre)::text = 'Fantasy'::text)
--   Rows Removed by Filter: 4
--   Buffers: shared hit=1
-- Planning Time: 0.087 ms
-- Execution Time: 0.035 ms


CREATE INDEX idx_book_author ON book(author);
EXPLAIN ANALYZE
SELECT * FROM book
WHERE author ILIKE '%Rowling%';
-- Seq Scan on book  (cost=0.00..1.06 rows=1 width=912) (actual time=0.022..0.024 rows=1.00 loops=1)
--   Filter: ((author)::text ~~* '%Rowling%'::text)
--   Rows Removed by Filter: 4
--   Buffers: shared hit=1
-- Planning:
--   Buffers: shared hit=18 read=1
-- Planning Time: 1.470 ms
-- Execution Time: 0.033 ms

CREATE INDEX idx_book_genre ON book(genre);
EXPLAIN ANALYZE
SELECT * FROM book WHERE genre = 'Fantasy';
-- Seq Scan on book  (cost=0.00..1.06 rows=1 width=912) (actual time=0.011..0.012 rows=1.00 loops=1)
--   Filter: ((genre)::text = 'Fantasy'::text)
--   Rows Removed by Filter: 4
--   Buffers: shared hit=1
-- Planning:
--   Buffers: shared hit=17 read=1
-- Planning Time: 1.329 ms
-- Execution Time: 0.026 ms

--3
-- Thử nghiệm các loại chỉ mục khác nhau:
-- B-tree cho genre

CREATE INDEX idx_book_genre2 ON book(genre);
EXPLAIN ANALYZE
SELECT * FROM book WHERE genre = 'Lịch sử';
-- GIN cho title hoặc description (phục vụ tìm kiếm full-text)
CREATE EXTENSION pg_trgm;
CREATE EXTENSION btree_gin;
CREATE INDEX idx_book_description
    ON book USING gin (description);

EXPLAIN ANALYZE SELECT * FROM book WHERE title ilike  'Đắc Nhân Tâm';
-- Seq Scan on book  (cost=0.00..1.06 rows=1 width=912) (actual time=0.010..0.015 rows=1.00 loops=1)
--   Filter: ((title)::text ~~* 'Đắc Nhân Tâm'::text)
--   Rows Removed by Filter: 4
--   Buffers: shared hit=1
-- Planning:
--   Buffers: shared hit=27
-- Planning Time: 0.753 ms
-- Execution Time: 0.023 ms

--4 Tạo một Clustered Index (sử dụng lệnh CLUSTER) trên bảng book theo cột genre và kiểm tra sự khác biệt trong hiệu suất
CREATE INDEX idx_book_genre3 ON book(genre);
CLUSTER book USING idx_book_genre;
EXPLAIN ANALYZE
SELECT * FROM book WHERE genre = 'Fantasy';
--5Viết báo cáo ngắn (5-7 dòng) giải thích:


-- Loại chỉ mục nào hiệu quả nhất cho từng loại truy vấn?

-- B-tree: hiệu quả nhất cho truy vấn so sánh bằng, phạm vi, và .
-- GIN: mạnh cho tìm kiếm full-text, JSON, mảng, và chuỗi con .
-- GiST: linh hoạt cho dữ liệu đặc biệt như không gian, hình học, hoặc tìm kiếm gần đúng.
-- Hash: chỉ hỗ trợ  và thường không khuyến khích vì B-tree nhanh hơn, ổn định hơn, và Hash index trước PostgreSQL 10 không được WAL-logged (dễ mất dữ liệu khi crash).








