package vn.news.model.bo;

import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import org.mindrot.jbcrypt.BCrypt;
import vn.news.model.bean.User;
import vn.news.model.dao.UserDAO;
import vn.news.model.dao.UserDAO.Credentials;

public class AuthBO {
    // Keep the BCrypt work comparable for an unknown email.
    private static final String DUMMY_HASH = "$2a$12$.FtT8PuEWUY4jAmmJfC9f.Xgdb3c2RqbVA8yow5L94q2oqfBTMZeu";
    private final UserDAO users = new UserDAO();

    public User authenticate(String email, String password) throws SQLException {
        String address = email == null ? "" : email.strip();
        if (address.isEmpty() || address.length() > 254 || password == null || password.isEmpty()
                || password.length() > 72 || password.getBytes(StandardCharsets.UTF_8).length > 72) {
            return null;
        }

        Credentials credentials = users.findByEmail(address);
        String hash = credentials == null ? DUMMY_HASH : credentials.passwordHash();
        try {
            if (!BCrypt.checkpw(password, hash) || credentials == null) return null;
        } catch (IllegalArgumentException ex) {
            return null;
        }

        User user = credentials.user();
        return User.ADMIN.equals(user.getRole()) || User.REPORTER.equals(user.getRole()) ? user : null;
    }
}
