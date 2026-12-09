package vn.news.model.bo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.net.URI;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.HashSet;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import vn.news.util.DBConnection;

@EnabledIfEnvironmentVariable(named = "NEWS_SEED_IT", matches = "true")
class SeedNewsTest {
    @Test
    void publishedSamplesHaveFullBodiesAndDiverseSources() throws SQLException {
        String query = """
                SELECT id, category_id, content FROM articles WHERE status = 'PUBLISHED'
                AND (id BETWEEN 920001 AND 920012 OR id BETWEEN 921001 AND 921006)
                """;
        Set<String> publishers = Set.of("moet.gov.vn", "unesco.org", "worldbank.org", "fifa.com", "the-afc.com");
        int published = 0;
        Set<Long> newCategories = new HashSet<>();
        Set<String> newSources = new HashSet<>();
        try (Connection db = DBConnection.getConnection(); Statement stmt = db.createStatement();
             ResultSet rows = stmt.executeQuery(query)) {
            while (rows.next()) {
                long id = rows.getLong("id");
                String[] parts = rows.getString("content").split("\n\nNguồn tham khảo: ", 2);
                assertEquals(2, parts.length, "Missing source for article " + id);
                assertTrue(parts[0].strip().split("(?U)\\s+").length >= 300, "Short article " + id);
                assertTrue(parts[0].contains("\n\n"), "Missing paragraph breaks in article " + id);
                URI source = URI.create(parts[1].lines().findFirst().orElseThrow());
                assertEquals("https", source.getScheme());
                if (id >= 921001) {
                    newCategories.add(rows.getLong("category_id"));
                    String host = source.getHost();
                    String publisher = publishers.stream()
                            .filter(domain -> domain.equals(host) || host.endsWith("." + domain))
                            .findFirst().orElseThrow(() -> new AssertionError("Unknown publisher for article " + id));
                    newSources.add(publisher);
                }
                published++;
            }
        }
        assertEquals(18, published);
        assertTrue(newCategories.size() >= 4);
        assertTrue(newSources.size() >= 4);
    }
}
