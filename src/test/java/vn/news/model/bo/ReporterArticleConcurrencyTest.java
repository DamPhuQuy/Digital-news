package vn.news.model.bo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import vn.news.model.bean.Article;
import vn.news.model.bean.ArticleStatus;
import vn.news.model.bo.ReporterArticleBO.StateConflictException;
import vn.news.util.DBConnection;

// Run against a disposable MySQL instance initialized with schema.sql and seed.sql.
@EnabledIfEnvironmentVariable(named = "NEWS_REPORTER_IT", matches = "true")
class ReporterArticleConcurrencyTest {
    private long reporterId;
    private long categoryId;
    private final ReporterArticleBO articles = new ReporterArticleBO();

    @BeforeEach
    void loadFixtureIds() throws SQLException {
        try (Connection db = DBConnection.getConnection(); Statement stmt = db.createStatement();
             ResultSet row = stmt.executeQuery("SELECT MIN(id), (SELECT MIN(id) FROM categories) "
                     + "FROM users WHERE role = 'REPORTER'")) {
            assertTrue(row.next());
            reporterId = row.getLong(1);
            categoryId = row.getLong(2);
            assertTrue(reporterId > 0 && categoryId > 0);
        }
    }

    @ParameterizedTest
    @EnumSource(value = ArticleStatus.class, names = {"DRAFT", "REJECTED"})
    void unchangedSaveSucceedsWhenTheArticleIsStillEditable(ArticleStatus status) throws SQLException {
        String reason = status == ArticleStatus.REJECTED ? "Bổ sung nguồn." : null;
        Article unchanged = insert(status, reason);
        try {
            articles.save(reporterId, unchanged);
            assertRow(unchanged, status, reason);
        } finally {
            deleteFixture(unchanged.getId());
        }
    }

    @Test
    void unchangedSaveCannotSucceedAfterConcurrentSubmission() throws Exception {
        Article unchanged = insert(ArticleStatus.DRAFT, null);
        ExecutorService executor = Executors.newSingleThreadExecutor();
        try (Connection writer = DBConnection.getConnection();
             PreparedStatement submit = writer.prepareStatement("UPDATE articles SET status = ? WHERE id = ?")) {
            writer.setAutoCommit(false);
            submit.setString(1, ArticleStatus.PENDING.name());
            submit.setLong(2, unchanged.getId());
            assertEquals(1, submit.executeUpdate());

            CountDownLatch started = new CountDownLatch(1);
            Future<?> save = executor.submit(() -> {
                started.countDown();
                articles.save(reporterId, unchanged);
                return null;
            });
            try {
                assertTrue(started.await(5, TimeUnit.SECONDS));
                assertThrows(TimeoutException.class, () -> save.get(600, TimeUnit.MILLISECONDS),
                        "An unchanged save must wait for the in-progress status update");
            } finally {
                writer.commit();
            }
            ExecutionException failure = assertThrows(ExecutionException.class, () -> save.get(5, TimeUnit.SECONDS));
            assertInstanceOf(StateConflictException.class, failure.getCause());
            assertRow(unchanged, ArticleStatus.PENDING, null);
        } finally {
            executor.shutdownNow();
            deleteFixture(unchanged.getId());
        }
    }

    private Article insert(ArticleStatus status, String reason) throws SQLException {
        Article article = new Article();
        article.setCategoryId(categoryId);
        article.setTitle("Reporter integration " + UUID.randomUUID());
        article.setSummary("");
        article.setContent("Nội dung giữ nguyên.");
        String sql = "INSERT INTO articles(author_id, category_id, title, content, status, rejection_reason) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setLong(1, reporterId);
            stmt.setLong(2, article.getCategoryId());
            stmt.setString(3, article.getTitle());
            stmt.setString(4, article.getContent());
            stmt.setString(5, status.name());
            stmt.setString(6, reason);
            assertEquals(1, stmt.executeUpdate());
            try (ResultSet keys = stmt.getGeneratedKeys()) {
                assertTrue(keys.next());
                article.setId(keys.getLong(1));
            }
        }
        return article;
    }

    private static void assertRow(Article article, ArticleStatus status, String reason) throws SQLException {
        String sql = "SELECT status, title, content, rejection_reason, published_at FROM articles WHERE id = ?";
        try (Connection db = DBConnection.getConnection(); PreparedStatement stmt = db.prepareStatement(sql)) {
            stmt.setLong(1, article.getId());
            try (ResultSet rows = stmt.executeQuery()) {
                assertTrue(rows.next());
                assertEquals(status.name(), rows.getString("status"));
                assertEquals(article.getTitle(), rows.getString("title"));
                assertEquals(article.getContent(), rows.getString("content"));
                assertEquals(reason, rows.getString("rejection_reason"));
                assertNull(rows.getTimestamp("published_at"));
            }
        }
    }

    private void deleteFixture(long id) throws SQLException {
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("DELETE FROM articles WHERE id = ? AND author_id = ?")) {
            stmt.setLong(1, id);
            stmt.setLong(2, reporterId);
            stmt.executeUpdate();
        }
    }
}
