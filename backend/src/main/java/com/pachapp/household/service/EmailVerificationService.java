package com.pachapp.household.service;

import com.pachapp.household.entity.EmailVerificationToken;
import com.pachapp.household.entity.User;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.EmailVerificationTokenRepository;
import com.pachapp.household.repository.UserRepository;
import jakarta.mail.internet.MimeMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

@Service
public class EmailVerificationService {

    private static final Logger log = LoggerFactory.getLogger(EmailVerificationService.class);
    private final SecureRandom random = new SecureRandom();

    private final EmailVerificationTokenRepository tokenRepo;
    private final UserRepository userRepo;
    private final ObjectProvider<JavaMailSender> mailSenderProvider;
    private final boolean mailEnabled;
    private final String fromAddress;
    private final String verifyBaseUrl;
    private final int expiryHours;

    public EmailVerificationService(
            EmailVerificationTokenRepository tokenRepo,
            UserRepository userRepo,
            ObjectProvider<JavaMailSender> mailSenderProvider,
            @Value("${pachapp.mail.enabled:false}") boolean mailEnabled,
            @Value("${pachapp.mail.from:no-reply@pachapp.local}") String fromAddress,
            @Value("${pachapp.mail.verify-base-url:http://localhost:8080}") String verifyBaseUrl,
            @Value("${pachapp.mail.token-expiry-hours:24}") int expiryHours) {
        this.tokenRepo = tokenRepo;
        this.userRepo = userRepo;
        this.mailSenderProvider = mailSenderProvider;
        this.mailEnabled = mailEnabled;
        this.fromAddress = fromAddress;
        this.verifyBaseUrl = verifyBaseUrl.replaceAll("/+$", "");
        this.expiryHours = Math.max(1, expiryHours);
    }

    @Transactional
    public EmailVerificationToken issueAndSendVerification(User user) {
        if (user.getEmail() == null || user.getEmail().isBlank()) {
            throw ApiException.badRequest("No email address associated with this account.");
        }
        if (user.isEmailVerified()) {
            throw ApiException.badRequest("Email is already verified.");
        }

        // Invalidate any previous unused tokens for this user
        Instant now = Instant.now();
        List<EmailVerificationToken> old = tokenRepo.findByUserIdAndUsedAtIsNullOrderByCreatedAtDesc(user.getId());
        for (EmailVerificationToken t : old) {
            t.setUsedAt(now);
        }
        if (!old.isEmpty()) {
            tokenRepo.saveAll(old);
        }

        String rawToken = UUID.randomUUID().toString().replace("-", "")
                + UUID.randomUUID().toString().replace("-", "");
        String code = String.format("%06d", random.nextInt(1_000_000));

        EmailVerificationToken entity = new EmailVerificationToken();
        entity.setUser(user);
        entity.setToken(rawToken);
        entity.setVerificationCode(code);
        entity.setCreatedAt(now);
        entity.setExpiresAt(now.plus(expiryHours, ChronoUnit.HOURS));
        entity = tokenRepo.save(entity);

        String verifyUrl = verifyBaseUrl + "/api/v1/auth/verify-email?token=" + rawToken;
        sendEmailOrLog(user, verifyUrl, code);
        return entity;
    }

    @Transactional
    public User verifyByToken(String rawToken) {
        if (rawToken == null || rawToken.isBlank()) {
            throw ApiException.badRequest("Verification token is missing.");
        }
        EmailVerificationToken vt = tokenRepo.findByToken(rawToken.trim())
                .orElseThrow(() -> ApiException.badRequest("Invalid verification link."));
        if (vt.getUsedAt() != null) {
            if (vt.getUser().isEmailVerified()) {
                return vt.getUser();
            }
            throw ApiException.badRequest("This verification link has already been replaced or used.");
        }
        if (vt.getExpiresAt().isBefore(Instant.now())) {
            throw ApiException.badRequest("This verification link has expired. Please request a new one.");
        }

        Instant now = Instant.now();
        vt.setUsedAt(now);
        tokenRepo.save(vt);

        User user = vt.getUser();
        user.setEmailVerified(true);
        user.setEmailVerifiedAt(now);
        user.setUpdatedAt(now);
        return userRepo.save(user);
    }

    @Transactional
    public User verifyByCode(Long userId, String code) {
        if (code == null || code.trim().isEmpty()) {
            throw ApiException.badRequest("Please enter the 6-digit verification code.");
        }
        String clean = code.replaceAll("\\s+", "");
        List<EmailVerificationToken> active = tokenRepo.findByUserIdAndUsedAtIsNullOrderByCreatedAtDesc(userId);
        if (active.isEmpty()) {
            User u = userRepo.findById(userId).orElseThrow(() -> ApiException.notFound("User not found."));
            if (u.isEmailVerified()) return u;
            throw ApiException.badRequest("No active verification code found. Please resend the email.");
        }
        EmailVerificationToken vt = active.get(0);
        if (vt.getExpiresAt().isBefore(Instant.now())) {
            throw ApiException.badRequest("Verification code has expired. Please resend a new one.");
        }
        if (!vt.getVerificationCode().equals(clean)) {
            throw ApiException.badRequest("Incorrect verification code.");
        }

        Instant now = Instant.now();
        vt.setUsedAt(now);
        tokenRepo.save(vt);

        User user = vt.getUser();
        user.setEmailVerified(true);
        user.setEmailVerifiedAt(now);
        user.setUpdatedAt(now);
        return userRepo.save(user);
    }

    private void sendEmailOrLog(User user, String verifyUrl, String code) {
        JavaMailSender sender = mailSenderProvider.getIfAvailable();
        if (mailEnabled && sender != null) {
            try {
                MimeMessage message = sender.createMimeMessage();
                MimeMessageHelper helper = new MimeMessageHelper(message, "UTF-8");
                helper.setFrom(fromAddress);
                helper.setTo(user.getEmail());
                helper.setSubject("Verify your PACHAPP account");
                helper.setText(buildEmailHtml(user.getFullName(), verifyUrl, code), true);
                sender.send(message);
                log.info("Verification email sent to {}", user.getEmail());
                return;
            } catch (Exception ex) {
                log.error("Failed to send SMTP email to {}: {}", user.getEmail(), ex.getMessage());
                throw ApiException.badRequest("Could not send verification email right now. Please check SMTP configuration.");
            }
        }

        // Local development fallback when SMTP is not configured (MAIL_ENABLED=false)
        log.info("""
                
                ================ PACHAPP EMAIL VERIFICATION (LOCAL DEV) ================
                To:    {}
                Code:  {}
                Link:  {}
                Open the Link in your browser (or enter Code in the app) to verify.
                Set MAIL_ENABLED=true and SMTP env vars to send real emails.
                ========================================================================
                """, user.getEmail(), code, verifyUrl);
    }

    private String buildEmailHtml(String fullName, String verifyUrl, String code) {
        String spacedCode = code.length() == 6 ? code.substring(0, 3) + " " + code.substring(3) : code;
        return """
                <div style="font-family:Arial,sans-serif;background:#F3F7F3;padding:24px;">
                  <div style="max-width:480px;margin:0 auto;background:#ffffff;border-radius:16px;padding:28px;border:1px solid #DDE7DD;">
                    <h2 style="color:#165222;margin:0 0 8px;">PACHAPP</h2>
                    <p style="color:#1C2920;font-size:15px;">Hello %s,</p>
                    <p style="color:#5A6B5F;font-size:14px;line-height:1.5;">
                      Tap the button below to verify your email address. Your PachApp will automatically load your dashboard once verified.
                    </p>
                    <div style="text-align:center;margin:24px 0;">
                      <a href="%s" style="background:#1F6E2E;color:#ffffff;text-decoration:none;padding:12px 26px;border-radius:10px;font-weight:bold;display:inline-block;">
                        Verify My Email
                      </a>
                    </div>
                    <p style="color:#5A6B5F;font-size:13px;text-align:center;">
                      Or enter this 6-digit code in the app:<br/>
                      <strong style="font-size:20px;color:#165222;letter-spacing:2px;">%s</strong>
                    </p>
                    <p style="color:#849488;font-size:12px;margin-top:20px;">
                      This link expires in %d hours. If you did not create a PachApp account, you can ignore this email.
                    </p>
                  </div>
                </div>
                """.formatted(fullName, verifyUrl, spacedCode, expiryHours);
    }
}
