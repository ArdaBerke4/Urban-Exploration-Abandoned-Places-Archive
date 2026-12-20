package com.urbexarchive.service;

import com.urbexarchive.dto.AuthDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.UserRepository;
import com.urbexarchive.security.JwtService;
import com.urbexarchive.security.TokenBlacklistService;
import com.urbexarchive.security.UserPrincipal;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Date;

@Service
public class AuthService {

    private static final String DEFAULT_ROLE_NAME = "Explorer";

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final TokenBlacklistService tokenBlacklistService;

    public AuthService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService,
            TokenBlacklistService tokenBlacklistService
    ) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.tokenBlacklistService = tokenBlacklistService;
    }

    /**
     * Transaction T1: Insert USER and assign default Explorer role in USER_ROLE atomically.
     */
    @Transactional
    public AuthDtos.AuthResponse register(AuthDtos.RegisterRequest request) {
        String username = request.username().trim();
        String email = request.email().trim().toLowerCase();
        String passwordHash = passwordEncoder.encode(request.password());

        Integer userId = userRepository.insertUser(username, email, passwordHash);
        Integer explorerRoleId = userRepository.findRoleIdByName(DEFAULT_ROLE_NAME)
                .orElseThrow(() -> new IllegalStateException("Default role 'Explorer' is missing from role table"));
        userRepository.assignRole(userId, explorerRoleId);

        UserPrincipal principal = userRepository.findPrincipalByUsername(username)
                .orElseThrow(() -> new IllegalStateException("Newly registered user could not be loaded"));
        AuthDtos.UserProfileResponse profile = userRepository.findProfileById(userId)
                .orElseThrow(() -> new IllegalStateException("Newly registered profile could not be loaded"));

        String token = jwtService.generateToken(principal);
        return new AuthDtos.AuthResponse(token, "Bearer", jwtService.getExpirationMs(), profile);
    }

    @Transactional(readOnly = true)
    public AuthDtos.AuthResponse login(AuthDtos.LoginRequest request) {
        UserPrincipal principal = userRepository.findPrincipalByUsernameOrEmail(request.usernameOrEmail().trim())
                .orElseThrow(() -> ApiException.unauthorized("Invalid credentials"));

        if (!passwordEncoder.matches(request.password(), principal.getPassword())) {
            throw ApiException.unauthorized("Invalid credentials");
        }

        AuthDtos.UserProfileResponse profile = userRepository.findProfileById(principal.getUserId())
                .orElseThrow(() -> ApiException.unauthorized("Invalid credentials"));
        String token = jwtService.generateToken(principal);
        return new AuthDtos.AuthResponse(token, "Bearer", jwtService.getExpirationMs(), profile);
    }

    public void logout(String authorizationHeader) {
        if (authorizationHeader == null || !authorizationHeader.startsWith("Bearer ")) {
            return;
        }
        String token = authorizationHeader.substring(7).trim();
        try {
            Claims claims = jwtService.parseAndValidate(token);
            Date exp = claims.getExpiration();
            tokenBlacklistService.revoke(claims.getId(), exp != null ? exp.toInstant() : Instant.now().plusSeconds(3600));
        } catch (JwtException ignored) {
            // Invalid or already-expired token requires no further action
        }
    }

    @Transactional(readOnly = true)
    public AuthDtos.UserProfileResponse getProfile(Integer userId) {
        return userRepository.findProfileById(userId)
                .orElseThrow(() -> ApiException.notFound("User not found"));
    }
}
