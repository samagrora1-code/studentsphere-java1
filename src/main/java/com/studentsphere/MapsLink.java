package com.studentsphere;

import java.net.URI;
import java.net.URISyntaxException;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Reads a Google Maps link. The link is never opened by the server. */
final class MapsLink {
    private static final String NUM = "(-?\\d+(?:\\.\\d+)?)";
    // Order matters: the pin (!3d..!4d) is more exact than the map centre (@lat,lng).
    private static final Pattern[] PATTERNS = {
        Pattern.compile("!3d" + NUM + "!4d" + NUM),
        Pattern.compile("@" + NUM + "," + NUM),
        Pattern.compile("[?&](?:q|ll|query|destination|center)=" + NUM + "," + NUM)
    };
    private static final Set<String> HOSTS = Set.of("google.com", "www.google.com", "maps.google.com",
        "google.co.in", "www.google.co.in", "maps.app.goo.gl", "goo.gl");

    private MapsLink() {}

    static boolean isGoogleMapsLink(String s) {
        try {
            URI u = new URI(s);
            return "https".equalsIgnoreCase(u.getScheme()) && u.getHost() != null && HOSTS.contains(u.getHost().toLowerCase());
        } catch (URISyntaxException e) {
            return false;
        }
    }

    /** Returns {lat, lng}, or null if the link has no coordinates (for example a short link). */
    static double[] coordinates(String link) {
        String text;
        try { text = URLDecoder.decode(link, StandardCharsets.UTF_8); } catch (IllegalArgumentException e) { text = link; }
        for (Pattern p : PATTERNS) {
            Matcher m = p.matcher(text);
            if (m.find()) {
                double lat = Double.parseDouble(m.group(1)), lng = Double.parseDouble(m.group(2));
                if (Math.abs(lat) <= 90 && Math.abs(lng) <= 180) return new double[] {lat, lng};
            }
        }
        return null;
    }
}
