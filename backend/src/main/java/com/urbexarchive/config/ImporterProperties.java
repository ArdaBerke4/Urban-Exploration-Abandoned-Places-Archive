package com.urbexarchive.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "app.importer")
public record ImporterProperties(
        String overpassUrl,
        String wikidataUrl,
        String userAgent,
        int timeoutSeconds
) {
    public String resolvedOverpassUrl() {
        return (overpassUrl != null && !overpassUrl.isBlank())
                ? overpassUrl
                : "https://overpass-api.de/api/interpreter";
    }

    public String resolvedWikidataUrl() {
        return (wikidataUrl != null && !wikidataUrl.isBlank())
                ? wikidataUrl
                : "https://query.wikidata.org/sparql";
    }

    public String resolvedUserAgent() {
        return (userAgent != null && !userAgent.isBlank())
                ? userAgent
                : "UrbexArchiveBackend/0.1 (CME3401 Academic Project)";
    }

    public int resolvedTimeoutSeconds() {
        return timeoutSeconds > 0 ? timeoutSeconds : 30;
    }
}
