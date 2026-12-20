package com.urbexarchive.security;

import com.urbexarchive.config.AppProperties;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class JwtAndBlacklistTest {

    private AppProperties testProps(String secret) {
        return new AppProperties(
                new AppProperties.Jwt(secret, 3600_000L, "urbex-test"),
                new AppProperties.Cors(List.of("http://localhost:5173")),
                new AppProperties.Media("./uploads", 10_485_760L, 52_428_800L),
                new AppProperties.RateLimit(20),
                new AppProperties.QueryLogging(true)
        );
    }

    @Test
    void rejectsShortJwtSecretAtStartup() {
        assertThatThrownBy(() -> new JwtService(testProps("too-short")))
                .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void generatesValidatesAndRevokesToken() {
        JwtService jwtService = new JwtService(testProps("0123456789abcdef0123456789abcdef0123456789"));
        UserPrincipal principal = new UserPrincipal(
                7, "alice", "alice@example.com", "hashed", null, Set.of("Explorer", "Researcher"));

        String token = jwtService.generateToken(principal);
        Claims claims = jwtService.parseAndValidate(token);

        assertThat(claims.getSubject()).isEqualTo("alice");
        assertThat(claims.get("uid", Integer.class)).isEqualTo(7);
        assertThat(claims.getId()).isNotBlank();

        // Tampered token must fail signature verification
        String tampered = token.substring(0, token.length() - 3) + "xxx";
        assertThatThrownBy(() -> jwtService.parseAndValidate(tampered))
                .isInstanceOf(JwtException.class);

        // Logout blacklist
        TokenBlacklistService blacklist = new TokenBlacklistService();
        assertThat(blacklist.isRevoked(claims.getId())).isFalse();
        blacklist.revoke(claims.getId(), Instant.now().plusSeconds(600));
        assertThat(blacklist.isRevoked(claims.getId())).isTrue();
    }
}
