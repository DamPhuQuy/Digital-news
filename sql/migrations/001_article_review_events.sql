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
