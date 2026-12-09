package vn.news.model.bo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.List;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import vn.news.model.bean.ArticleStatus;
import vn.news.model.bean.ReviewEvent;
import vn.news.model.bean.User;
import vn.news.model.bo.ReporterArticleBO.ArticleNotFoundException;
import vn.news.model.bo.ReporterArticleBO.StateConflictException;
import vn.news.util.DBConnection;

@EnabledIfEnvironmentVariable(named = "NEWS_REPORTER_IT", matches = "true")
class ReviewHistoryTest {
    private final ReporterArticleBO reporter = new ReporterArticleBO();
    private final ReviewBO review = new ReviewBO();
    private User admin;
    private User owner;
    private User other;
    private long id;

    @BeforeEach
    void createDraft() throws SQLException {
        try (Connection db = DBConnection.getConnection(); Statement stmt = db.createStatement()) {
            try (ResultSet users = stmt.executeQuery("SELECT id, display_name, role FROM users ORDER BY id")) {
                while (users.next()) {
                    User user = new User(users.getLong(1), users.getString(2), users.getString(3));
                    if (User.ADMIN.equals(user.getRole())) admin = user;
                    else if (owner == null) owner = user;
                    else other = user;
                }
            }
            assertNotNull(admin);
            assertNotNull(owner);
            assertNotNull(other);
            try (PreparedStatement insert = db.prepareStatement(
                    "INSERT INTO articles(author_id,category_id,title,content) "
                    + "SELECT ?,MIN(id),'Test lịch sử','Nội dung' FROM categories", Statement.RETURN_GENERATED_KEYS)) {
                insert.setLong(1, owner.getId());
                assertEquals(1, insert.executeUpdate());
                try (ResultSet keys = insert.getGeneratedKeys()) {
                    assertTrue(keys.next());
                    id = keys.getLong(1);
                }
            }
        }
    }

    @AfterEach
    void removeDraft() throws SQLException {
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("DELETE FROM articles WHERE id = ?")) {
            stmt.setLong(1, id);
            stmt.executeUpdate();
        }
    }

    @Test
    void recordsOnlySuccessfulTransitionsInOrder() throws SQLException {
        assertTrue(review.history(id, admin).isEmpty());
        assertTrue(review.history(id, owner).isEmpty());
        assertThrows(ArticleNotFoundException.class, () -> review.history(id, other));
        assertThrows(ArticleNotFoundException.class, () -> review.history(id, null));
        assertThrows(ArticleNotFoundException.class, () -> review.history(-1, admin));
        assertThrows(ArticleNotFoundException.class, () -> reporter.submit(other.getId(), id));
        reporter.submit(owner.getId(), id);
        assertThrows(StateConflictException.class, () -> reporter.submit(owner.getId(), id));
        assertThrows(IllegalArgumentException.class, () -> review.reject(id, "  ", admin));
        assertThrows(SecurityException.class, () -> review.publish(id, other));
        assertTrue(review.reject(id, "  Bổ sung nguồn.  ", admin));
        reporter.submit(owner.getId(), id);
        assertTrue(review.publish(id, admin));
        assertFalse(review.publish(id, admin));
        assertTrue(review.unpublish(id, "Đính chính số liệu.", admin));
        assertTrue(review.findByStatus("REJECTED").stream().anyMatch(article -> article.getId() == id));
        for (User viewer : List.of(owner, admin)) {
            List<ReviewEvent> events = review.history(id, viewer);
            assertEquals(5, events.size());
            assertEvent(events.get(0), owner, ArticleStatus.DRAFT, ArticleStatus.PENDING, null);
            assertEvent(events.get(1), admin, ArticleStatus.PENDING, ArticleStatus.REJECTED, "Bổ sung nguồn.");
            assertEvent(events.get(2), owner, ArticleStatus.REJECTED, ArticleStatus.PENDING, null);
            assertEvent(events.get(3), admin, ArticleStatus.PENDING, ArticleStatus.PUBLISHED, null);
            assertEvent(events.get(4), admin, ArticleStatus.PUBLISHED, ArticleStatus.REJECTED, "Đính chính số liệu.");
            for (int i = 1; i < events.size(); i++) {
                assertFalse(events.get(i).getOccurredAt().before(events.get(i - 1).getOccurredAt()));
            }
        }
        assertThrows(ArticleNotFoundException.class, () -> review.history(id, other));
    }

    @Test
    void rollsBackPublicationIfEventInsertFails() throws SQLException {
        reporter.submit(owner.getId(), id);
        User missingActor = new User(-1, "Missing", User.ADMIN);
        SQLException failure = assertThrows(SQLException.class, () -> review.publish(id, missingActor));
        assertEquals(1452, failure.getErrorCode());
        assertEquals(1, review.history(id, owner).size());
        try (Connection db = DBConnection.getConnection();
             PreparedStatement stmt = db.prepareStatement("SELECT status, published_at FROM articles WHERE id = ?")) {
            stmt.setLong(1, id);
            try (ResultSet row = stmt.executeQuery()) {
                assertTrue(row.next());
                assertEquals("PENDING", row.getString(1));
                assertNull(row.getTimestamp(2));
            }
        }
        assertTrue(review.publish(id, admin));
    }

    private static void assertEvent(ReviewEvent event, User actor, ArticleStatus from, ArticleStatus to, String reason) {
        assertEquals(actor.getDisplayName(), event.getActorName());
        assertEquals(from, event.getFromStatus());
        assertEquals(to, event.getToStatus());
        assertEquals(reason, event.getReason());
        assertNotNull(event.getOccurredAt());
    }
}
