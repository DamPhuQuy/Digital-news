
CREATE DATABASE news_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE news_db;


-- 1. USERS

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT,
    display_name VARCHAR(120) NOT NULL,
    email VARCHAR(254) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20)
        COLLATE utf8mb4_0900_as_cs NOT NULL,

    PRIMARY KEY (id),

    CONSTRAINT uq_users_email
        UNIQUE (email),

    CONSTRAINT chk_users_role
        CHECK (role IN ('ADMIN', 'REPORTER')),

    CONSTRAINT chk_users_display_name
        CHECK (CHAR_LENGTH(TRIM(display_name)) > 0)
) ENGINE = InnoDB;


-- 2. CATEGORIES

CREATE TABLE categories (
    id BIGINT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,

    PRIMARY KEY (id),

    CONSTRAINT uq_categories_name
        UNIQUE (name),

    CONSTRAINT chk_categories_name
        CHECK (CHAR_LENGTH(TRIM(name)) > 0)
) ENGINE = InnoDB;


-- 3. ARTICLES

CREATE TABLE articles (
    id BIGINT AUTO_INCREMENT,
    author_id BIGINT NOT NULL,
    category_id BIGINT NOT NULL,

    title VARCHAR(255) NOT NULL,
    summary VARCHAR(500) NOT NULL DEFAULT '',
    content TEXT NOT NULL,
    image_url VARCHAR(2048),

    status VARCHAR(20)
        COLLATE utf8mb4_0900_as_cs
        NOT NULL DEFAULT 'DRAFT',

    rejection_reason VARCHAR(500),

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    published_at DATETIME,

    PRIMARY KEY (id),

    CONSTRAINT fk_articles_author
        FOREIGN KEY (author_id)
        REFERENCES users(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_articles_category
        FOREIGN KEY (category_id)
        REFERENCES categories(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_articles_status
        CHECK (
            status IN (
                'DRAFT',
                'PENDING',
                'PUBLISHED',
                'REJECTED'
            )
        ),

    CONSTRAINT chk_articles_title
        CHECK (CHAR_LENGTH(TRIM(title)) > 0),

    CONSTRAINT chk_articles_content
        CHECK (CHAR_LENGTH(TRIM(content)) > 0),

    CONSTRAINT chk_articles_published_at
        CHECK (
            (status = 'PUBLISHED'
                AND published_at IS NOT NULL)
            OR
            (status <> 'PUBLISHED'
                AND published_at IS NULL)
        ),

    CONSTRAINT chk_articles_rejection_reason
        CHECK (
            (status = 'REJECTED'
                AND rejection_reason IS NOT NULL
                AND CHAR_LENGTH(
                    TRIM(rejection_reason)
                ) > 0)
            OR
            (status <> 'REJECTED'
                AND rejection_reason IS NULL)
        ),

    INDEX idx_articles_author_created (
        author_id, created_at DESC, id DESC
    ),

    INDEX idx_articles_status_published (
        status, published_at DESC, id DESC
    ),

    INDEX idx_articles_category_status_published (
        category_id, status,
        published_at DESC, id DESC
    )
) ENGINE = InnoDB;
