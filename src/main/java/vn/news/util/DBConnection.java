package vn.news.util;

import com.mysql.cj.jdbc.MysqlDataSource;
import io.github.cdimascio.dotenv.Dotenv;
import java.sql.Connection;
import java.sql.SQLException;

public final class DBConnection {
    private static final MysqlDataSource SOURCE = configure();

    private DBConnection() {}

    private static MysqlDataSource configure() {
        Dotenv env = Dotenv.configure().ignoreIfMissing().load();
        MysqlDataSource source = new MysqlDataSource();
        source.setURL(env.get("NEWS_DB_URL", "jdbc:mysql://localhost:3306/news_db"));
        source.setUser(env.get("NEWS_DB_USER"));
        source.setPassword(env.get("NEWS_DB_PASSWORD"));
        return source;
    }

    public static Connection getConnection() throws SQLException {
        return SOURCE.getConnection();
    }
}
