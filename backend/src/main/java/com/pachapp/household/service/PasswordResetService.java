package com.pachapp.household.service;

import com.pachapp.household.entity.PasswordResetToken;
import com.pachapp.household.entity.User;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.PasswordResetTokenRepository;
import com.pachapp.household.repository.UserRepository;
import jakarta.mail.internet.MimeMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;

@Service
public class PasswordResetService {

    private static final Logger log = LoggerFactory.getLogger(PasswordResetService.class);
    private final SecureRandom random = new SecureRandom();

    private final PasswordResetTokenRepository tokenRepo;
    private final UserRepository userRepo;
    private final PasswordEncoder passwordEncoder;
    private final ObjectProvider<JavaMailSender> mailSenderProvider;
    private final boolean mailEnabled;
    private final String fromAddress;

    public PasswordResetService(
            PasswordResetTokenRepository tokenRepo,
            UserRepository userRepo,
            PasswordEncoder passwordEncoder,
            ObjectProvider<JavaMailSender> mailSenderProvider,
            @Value("${pachapp.mail.enabled:false}") boolean mailEnabled,
            @Value("${pachapp.mail.from:no-reply@pachapp.local}") String fromAddress) {
        this.tokenRepo = tokenRepo;
        this.userRepo = userRepo;
        this.passwordEncoder = passwordEncoder;
        this.mailSenderProvider = mailSenderProvider;
        this.mailEnabled = mailEnabled;
        this.fromAddress = fromAddress;
    }

    @Transactional
    public void requestReset(String email) {
        if (email == null || email.trim().isEmpty()) {
            throw ApiException.badRequest("Please enter your email address.");
        }
        Optional<User> opt = userRepo.findByEmailIgnoreCase(email.trim());
        // Silently return so callers cannot enumerate registered accounts
        if (opt.isEmpty() || !opt.get().isActive()) {
            return;
        }
        User user = opt.get();
        Instant now = Instant.now();
        List<PasswordResetToken> old = tokenRepo.findByUserIdAndUsedAtIsNullOrderByCreatedAtDesc(user.getId());
        for (PasswordResetToken t : old) {
            t.setUsedAt(now);
        }
        if (!old.isEmpty()) {
            tokenRepo.saveAll(old);
        }

        String code = String.format("%06d", random.nextInt(1_000_000));
        PasswordResetToken entity = new PasswordResetToken();
        entity.setUser(user);
        entity.setResetCode(code);
        entity.setCreatedAt(now);
        entity.setExpiresAt(now.plus(15, ChronoUnit.MINUTES));
        tokenRepo.save(entity);

        sendResetEmailOrLog(user, code);
    }

    @Transactional
    public void resetPassword(String email, String code, String newPassword) {
        if (email == null || code == null) {
            throw ApiException.badRequest("Email and reset code are required.");
        }
        User user = userRepo.findByEmailIgnoreCase(email.trim())
                .orElseThrow(() -> ApiException.badRequest("Invalid email or reset code."));
        List<PasswordResetToken> active = tokenRepo.findByUserIdAndUsedAtIsNullOrderByCreatedAtDesc(user.getId());
        if (active.isEmpty()) {
            throw ApiException.badRequest("No active reset code found. Please request a new code.");
        }
        PasswordResetToken token = active.get(0);
        if (token.getExpiresAt().isBefore(Instant.now())) {
            throw ApiException.badRequest("Reset code has expired. Please request a new one.");
        }
        String cleanCode = code.replaceAll("\\s+", "");
        if (!token.getResetCode().equals(cleanCode)) {
            throw ApiException.badRequest("Incorrect reset code.");
        }

        Instant now = Instant.now();
        token.setUsedAt(now);
        tokenRepo.save(token);

        user.setPasswordHash(passwordEncoder.encode(newPassword));
        user.setUpdatedAt(now);
        userRepo.save(user);
    }

    private void sendResetEmailOrLog(User user, String code) {
        String spacedCode = code.length() == 6 ? code.substring(0, 3) + " " + code.substring(3) : code;
        JavaMailSender sender = mailSenderProvider.getIfAvailable();
        if (mailEnabled && sender != null) {
            try {
                MimeMessage message = sender.createMimeMessage();
                MimeMessageHelper helper = new MimeMessageHelper(message, "UTF-8");
                helper.setFrom(fromAddress);
                helper.setTo(user.getEmail());
                helper.setSubject("PACHAPP Password Reset Code");
                helper.setText("""
                        <div style="font-family:Arial,sans-serif;background:#F3F7F3;padding:24px;">
                          <div style="max-width:460px;margin:0 auto;background:#ffffff;border-radius:16px;padding:28px;border:1px solid #DDE7DD;">
                            <h2 style="color:#165222;margin:0 0 8px;">PACHAPP</h2>
                            <p style="color:#1C2920;font-size:15px;">Hello %s,</p>
                            <p style="color:#5A6B5F;font-size:14px;line-height:1.5;">
                              Use the 6-digit code below to reset your password:
                            </p>
                            <div style="text-align:center;margin:22px 0;padding:14px;background:#E7F3E9;border-radius:12px;">
                              <strong style="font-size:26px;color:#165222;letter-spacing:3px;">%s</strong>
                            </div>
                            <p style="color:#849488;font-size:12px;">
                              This code expires in 15 minutes. If you did not request a password reset, you can safely ignore this email.
                            </p>
                          </div>
                        </div>
                        """.formatted(user.getFullName(), spacedCode), true);
                sender.send(message);
                log.info("Password reset email sent to {}", user.getEmail());
                return;
            } catch (Exception ex) {
                log.error("Failed to send password reset email to {}: {}", user.getEmail(), ex.getMessage());
                throw ApiException.badRequest("Could not send reset email right now. Please try again shortly.");
            }
        }

        log.info("""
                
                ================ PACHAPP PASSWORD RESET (LOCAL DEV) ================
                To:    {}
                Code:  {}
                Expires in 15 minutes.
                ====================================================================
                """, user.getEmail(), code);
    }
}
