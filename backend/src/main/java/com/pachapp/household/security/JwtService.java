package com.pachapp.household.security;

import com.pachapp.household.entity.Role;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

@Service
public class JwtService {

    private final SecretKey signingKey;
    private final long expirationMs;

    public JwtService(
            @Value("${pachapp.jwt.secret}") String secret,
            @Value("${pachapp.jwt.expiration-ms}") long expirationMs) {
        this.signingKey = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        this.expirationMs = expirationMs;
    }

    public String generateToken(Long userId, String subject, Role role) {
        return generateTokenWithExpiry(userId, subject, role, expirationMs);
    }

    public String generatePendingVerificationToken(Long userId, String email) {
        // Short-lived 1-hour token restricted strictly to verification polling/resending
        return generateTokenWithExpiry(userId, email, Role.PENDING_VERIFICATION, 3_600_000L);
    }

    private String generateTokenWithExpiry(Long userId, String subject, Role role, long ttlMs) {
        Date now = new Date();
        var builder = Jwts.builder()
                .subject(subject)
                .claim("uid", userId)
                .claim("role", role.name())
                .issuedAt(now);
        // ttlMs <= 0 means no automatic expiry (user stays logged in until manual Logout)
        if (ttlMs > 0) {
            builder.expiration(new Date(now.getTime() + ttlMs));
        }
        return builder.signWith(signingKey).compact();
    }

    public Claims parseToken(String token) {
        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public Long extractUserId(String token) {
        Object uid = parseToken(token).get("uid");
        if (uid instanceof Integer i) return i.longValue();
        if (uid instanceof Long l) return l;
        return Long.parseLong(String.valueOf(uid));
    }

    public String extractRole(String token) {
        return parseToken(token).get("role", String.class);
    }

    public boolean isValid(String token) {
        try {
            Claims claims = parseToken(token);
            Date exp = claims.getExpiration();
            return exp == null || exp.after(new Date());
        } catch (Exception ex) {
            return false;
        }
    }
}
