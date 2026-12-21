package com.urbexarchive.util;

import java.text.Normalizer;
import java.util.regex.Pattern;

/**
 * Normalizes location names (country, city, district) to a single canonical ASCII form
 * so diacritic variants such as "İzmir" and "Izmir" or "İstanbul" and "Istanbul"
 * are stored, searched, and grouped consistently.
 */
public final class LocationNormalizer {

    private static final Pattern COMBINING_MARKS = Pattern.compile("\\p{M}+");
    private static final Pattern MULTI_SPACE = Pattern.compile("\\s+");

    private LocationNormalizer() {}

    public static String normalize(String raw) {
        if (raw == null) {
            return null;
        }
        String trimmed = MULTI_SPACE.matcher(raw.trim()).replaceAll(" ");
        if (trimmed.isEmpty()) {
            return trimmed;
        }
        // Handle Turkish dotless/dotted I explicitly before NFD decomposition
        String turkishFolded = trimmed
                .replace('\u0130', 'I')  // İ -> I
                .replace('\u0131', 'i'); // ı -> i
        String decomposed = Normalizer.normalize(turkishFolded, Normalizer.Form.NFD);
        return COMBINING_MARKS.matcher(decomposed).replaceAll("");
    }
}
