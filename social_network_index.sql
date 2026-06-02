CREATE DATABASE SocialNetworkDB;

CREATE SCHEMA IF NOT EXISTS social;

SET search_path TO social;


DROP TABLE IF EXISTS post_like;
DROP TABLE IF EXISTS post;

CREATE TABLE post
(
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT,
    tags TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public BOOLEAN DEFAULT TRUE
);


-- TẠO BẢNG POST_LIKE

CREATE TABLE post_like
(
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);



-- THÊM 500.000 BÀI ĐĂNG MẪU

INSERT INTO post
(
    user_id,
    content,
    tags,
    created_at,
    is_public
)
SELECT
    (gs % 10000) + 1,

    CASE
        WHEN gs % 10 = 0 THEN 'Bài viết chia sẻ về du lịch Đà Nẵng và trải nghiệm cá nhân'
        WHEN gs % 10 = 1 THEN 'Bài viết về học lập trình PostgreSQL và Backend'
        WHEN gs % 10 = 2 THEN 'Nội dung chia sẻ kiến thức công nghệ và cơ sở dữ liệu'
        WHEN gs % 10 = 3 THEN 'Bài đăng về cuộc sống hằng ngày và học tập'
        ELSE 'Nội dung bài viết mạng xã hội số ' || gs
        END,

    CASE
        WHEN gs % 5 = 0 THEN ARRAY['travel', 'life']
        WHEN gs % 5 = 1 THEN ARRAY['technology', 'database']
        WHEN gs % 5 = 2 THEN ARRAY['study', 'backend']
        WHEN gs % 5 = 3 THEN ARRAY['music', 'life']
        ELSE ARRAY['education', 'postgresql']
        END,

    CURRENT_TIMESTAMP - ((gs % 365) || ' days')::INTERVAL,

    CASE
        WHEN gs % 4 = 0 THEN FALSE
        ELSE TRUE
        END

FROM generate_series(1, 500000) AS gs;


--  THÊM DỮ LIỆU LƯỢT THÍCH MẪU

INSERT INTO post_like
(
    user_id,
    post_id
)
SELECT
    (gs % 10000) + 1,
    gs
FROM generate_series(1, 100000) AS gs;

--  CẬP NHẬT THỐNG KÊ


ANALYZE post;
ANALYZE post_like;



--  KIỂM TRA SỐ LƯỢNG DỮ LIỆU

SELECT
    COUNT(post_id) AS total_posts
FROM post;

SELECT
    COUNT(post_id) AS total_likes
FROM post_like;


EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE is_public = TRUE
  AND LOWER(content) LIKE '%du lịch%';

CREATE INDEX idx_post_lower_content
    ON post (LOWER(content));


ANALYZE post;


EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE is_public = TRUE
  AND LOWER(content) LIKE '%du lịch%';


CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX idx_post_content_trgm
    ON post
    USING GIN (LOWER(content) gin_trgm_ops);


ANALYZE post;


EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE is_public = TRUE
  AND LOWER(content) LIKE '%du lịch%';

EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE tags @> ARRAY['travel'];

CREATE INDEX idx_post_tags_gin
    ON post
    USING GIN (tags);


ANALYZE post;

EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE tags @> ARRAY['travel'];

EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE is_public = TRUE
  AND created_at >= NOW() - INTERVAL '7 days';


CREATE INDEX idx_post_recent_public
    ON post(created_at DESC)
    WHERE is_public = TRUE;


ANALYZE post;

EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE is_public = TRUE
  AND created_at >= NOW() - INTERVAL '7 days';


EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE user_id IN (10, 20, 30, 40, 50)
ORDER BY created_at DESC
    LIMIT 20;


CREATE INDEX idx_post_user_created_at
    ON post(user_id, created_at DESC);


ANALYZE post;


EXPLAIN ANALYZE
SELECT
    post_id,
    user_id,
    content,
    tags,
    created_at,
    is_public
FROM post
WHERE user_id IN (10, 20, 30, 40, 50)
ORDER BY created_at DESC
    LIMIT 20;


SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'social'
  AND tablename IN ('post', 'post_like');

