package vn.news.util;

import java.net.URI;
import java.net.URISyntaxException;

public final class ImageUrl {
    private ImageUrl() {}

    public static String httpUrlOrNull(String value) {
        if (value == null || value.isBlank()) return null;
        try {
            URI uri = new URI(value);
            if (("http".equalsIgnoreCase(uri.getScheme()) || "https".equalsIgnoreCase(uri.getScheme()))
                    && uri.getHost() != null && uri.getRawUserInfo() == null && uri.getPort() <= 65535) {
                return value;
            }
        } catch (URISyntaxException ignored) {
            // Omit invalid image URLs.
        }
        return null;
    }
}
