package vn.news.util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.UUID;

public final class CsrfToken {
    private static final String NAME = "csrfToken";

    private CsrfToken() {}

    public static void ensure(HttpSession session) {
        synchronized (session) {
            if (session.getAttribute(NAME) == null) rotate(session);
        }
    }

    public static void rotate(HttpSession session) {
        session.setAttribute(NAME, UUID.randomUUID().toString());
    }

    public static boolean isValid(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute(NAME) instanceof String expected)) return false;
        String submitted = req.getParameter(NAME);
        return submitted != null && submitted.length() == expected.length()
                && MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8),
                        submitted.getBytes(StandardCharsets.UTF_8));
    }
}
