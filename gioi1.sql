create schema gioi1;
set search_path to gioi1;
CREATE TABLE post (
                      post_id SERIAL PRIMARY KEY,
                      user_id INT NOT NULL,
                      content TEXT,
                      tags TEXT[],
                      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                      is_public BOOLEAN DEFAULT TRUE
);

CREATE TABLE post_like (
                           user_id INT NOT NULL,
                           post_id INT NOT NULL,
                           liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                           PRIMARY KEY (user_id, post_id)
);
-- Chèn bài viết
INSERT INTO post (user_id, content, tags, is_public)
VALUES
    (1, 'Bài viết du lịch của tôi!', ARRAY['giới thiệu', 'cá nhân'], TRUE),
    (2, 'Hôm nay trời đẹp quá!', ARRAY['thời tiết', 'cuộc sống'], TRUE),
    (3, 'Bí quyết học SQL hiệu quả', ARRAY['học tập', 'SQL'], FALSE);

-- Chèn lượt thích bài viết
INSERT INTO post_like (user_id, post_id)
VALUES
    (2, 1),
    (3, 1),
    (1, 2);
--1
CREATE INDEX idx_post_public_content ON post (is_public, content);
EXPLAIN ANALYZE
select * from post where is_public = true and content ilike '%du lịch%';
-- Seq Scan on post  (cost=0.00..1.04 rows=1 width=81) (actual time=0.038..0.043 rows=1.00 loops=1)
--   Filter: (is_public AND (content ~~* '%du lịch%'::text))
--   Rows Removed by Filter: 2
--   Buffers: shared hit=1
-- Planning Time: 0.137 ms
-- Execution Time: 0.059 ms


--Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
create index post_content on post (lower(content));
EXPLAIN ANALYZE
select * from post where lower(content) ilike '%du lịch%';
-- Seq Scan on post  (cost=0.00..1.04 rows=1 width=81) (actual time=0.019..0.023 rows=1.00 loops=1)
--   Filter: (lower(content) ~~* '%du lịch%'::text)
--   Rows Removed by Filter: 2
--   Buffers: shared hit=1
-- Planning Time: 0.057 ms
-- Execution Time: 0.032 ms
--2
CREATE INDEX idx_post_tags_gin ON post USING GIN (tags);
EXPLAIN ANALYZE SELECT * FROM post WHERE tags @> ARRAY['travel'];


-- Seq Scan on post  (cost=0.00..1.04 rows=1 width=81) (actual time=1.927..1.928 rows=0.00 loops=1)
--   Filter: (tags @> '{travel}'::text[])
--   Rows Removed by Filter: 3
--   Buffers: shared hit=7
-- Planning:
--   Buffers: shared hit=23 dirtied=1
-- Planning Time: 2.614 ms
-- Execution Time: 1.939 ms


--3
CREATE INDEX idx_post_recent_public
    ON post(created_at DESC)
    WHERE is_public = TRUE;
EXPLAIN ANALYZE
SELECT * FROM post
WHERE is_public = TRUE AND created_at >= NOW() - INTERVAL '7 days';


-- Seq Scan on post  (cost=0.00..1.05 rows=1 width=81) (actual time=0.010..0.011 rows=2.00 loops=1)
--   Filter: (is_public AND (created_at >= (now() - '7 days'::interval)))
--   Rows Removed by Filter: 1
--   Buffers: shared hit=1
-- Planning:
--   Buffers: shared hit=19 read=1
-- Planning Time: 1.234 ms
-- Execution Time: 0.021 ms


--4
CREATE INDEX idx_post_user_recent ON post (user_id, created_at DESC);

EXPLAIN ANALYZE
SELECT * FROM post
WHERE user_id IN (2, 3, 5)
ORDER BY created_at DESC
LIMIT 20;

-- Planning Time: 1.807 ms
-- Execution Time: 0.026 ms

