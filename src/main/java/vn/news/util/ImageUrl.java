package vn.news.util;

import java.net.URI;
import java.net.URISyntaxException;

public final class ImageUrl {
    private ImageUrl() {}

    public static boolean isValid(String value) {
        if (value == null || value.isBlank()) return false;
        try {
            URI uri = new URI(value);
            return ("http".equalsIgnoreCase(uri.getScheme()) || "https".equalsIgnoreCase(uri.getScheme()))
                    && uri.getHost() != null && uri.getRawUserInfo() == null && uri.getPort() <= 65535;
        } catch (URISyntaxException ignored) {
            return false;
        }
    }
}
