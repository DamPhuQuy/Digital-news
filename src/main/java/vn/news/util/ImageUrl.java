package vn.news.util;

import java.net.URI;
import java.net.URISyntaxException;
import java.util.regex.Pattern;

public final class ImageUrl {
    private static final Pattern LOCAL_IMAGE = Pattern.compile("/assets/news/[A-Za-z0-9_-]+\\.(jpg|png|webp)");

    private ImageUrl() {}

    public static String safeUrlOrNull(String value) {
        if (value == null || value.isBlank()) return null;
        if (LOCAL_IMAGE.matcher(value).matches()) return value;
        try {
            URI uri = new URI(value);
            if (("http".equalsIgnoreCase(uri.getScheme()) || "https".equalsIgnoreCase(uri.getScheme()))
                    && uri.getHost() != null && uri.getRawUserInfo() == null
                    && uri.getPort() <= 65535) {
                return value;
            }
        } catch (URISyntaxException ignored) {
            // Omit invalid image URLs.
        }
        return null;
    }
}
