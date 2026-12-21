package com.urbexarchive.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

class LocationNormalizerTest {

    @Test
    void foldsTurkishAndEuropeanDiacriticsToCanonicalAscii() {
        assertEquals("Izmir", LocationNormalizer.normalize("İzmir"));
        assertEquals("Izmir", LocationNormalizer.normalize("Izmir"));
        assertEquals("Istanbul", LocationNormalizer.normalize("İstanbul"));
        assertEquals("Aydin", LocationNormalizer.normalize("Aydın"));
        assertEquals("Mugla", LocationNormalizer.normalize("Muğla"));
        assertEquals("Odemis", LocationNormalizer.normalize("Ödemiş"));
        assertEquals("Beyoglu", LocationNormalizer.normalize("Beyoğlu"));
        assertEquals("Planterwald", LocationNormalizer.normalize("Plänterwald"));
        assertEquals("Nohedes", LocationNormalizer.normalize("Nohèdes"));
        assertEquals("Acoran", LocationNormalizer.normalize("Acorán"));
    }

    @Test
    void trimsAndCollapsesWhitespaceAndHandlesNull() {
        assertEquals("New York", LocationNormalizer.normalize("  New   York  "));
        assertEquals("", LocationNormalizer.normalize("   "));
        assertNull(LocationNormalizer.normalize(null));
    }
}
