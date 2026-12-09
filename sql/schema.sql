CREATE DATABASE IF NOT EXISTS news_db
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE news_db;

-- 1. USERS
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    display_name VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    CHECK (role IN ('ADMIN', 'REPORTER'))
) ENGINE = InnoDB;

-- 2. CATEGORIES
CREATE TABLE categories (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- 3. ARTICLES
CREATE TABLE articles (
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
CREATE TABLE article_review_events (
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
