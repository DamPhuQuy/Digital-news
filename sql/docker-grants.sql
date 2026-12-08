-- MySQL's entrypoint creates news_app before running these init files.
GRANT SELECT ON news_db.users TO 'news_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON news_db.categories TO 'news_app'@'%';
GRANT SELECT, INSERT, UPDATE, DELETE ON news_db.articles TO 'news_app'@'%';
