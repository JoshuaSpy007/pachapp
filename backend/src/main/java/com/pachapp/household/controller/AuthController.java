package com.pachapp.household.controller;

import com.pachapp.household.dto.HouseholdDtos.*;
import com.pachapp.household.service.AuthService;
import com.pachapp.household.service.EmailVerificationService;
import com.pachapp.household.service.PasswordResetService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/auth")
@Tag(name = "Authentication", description = "Household registration, email verification, login, and password management")
public class AuthController {

    private final AuthService authService;
    private final EmailVerificationService emailVerificationService;
    private final PasswordResetService passwordResetService;

    public AuthController(AuthService authService,
                          EmailVerificationService emailVerificationService,
                          PasswordResetService passwordResetService) {
        this.authService = authService;
        this.emailVerificationService = emailVerificationService;
        this.passwordResetService = passwordResetService;
    }

    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    @Operation(summary = "Register a new household account (sends verification email if email is provided)")
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @PostMapping("/login")
    @Operation(summary = "Sign in with email or phone number")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @GetMapping(value = "/verify-email", produces = MediaType.TEXT_HTML_VALUE)
    @Operation(summary = "Verify household email from the clickable link sent by email")
    public ResponseEntity<String> verifyEmailLink(@RequestParam("token") String token) {
        try {
            var user = emailVerificationService.verifyByToken(token);
            String html = """
                    <!DOCTYPE html>
                    <html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
                    <title>PACHAPP • Email Verified</title>
                    <style>
                      body{margin:0;font-family:Arial,sans-serif;background:#F3F7F3;display:flex;min-height:100vh;align-items:center;justify-content:center;padding:20px;}
                      .card{background:#fff;max-width:420px;width:100%%;border-radius:20px;padding:32px;text-align:center;border:1px solid #DDE7DD;box-shadow:0 10px 28px rgba(22,82,34,.08);}
                      .badge{width:64px;height:64px;border-radius:50%%;background:#E7F3E9;color:#1F6E2E;font-size:32px;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;}
                      h1{color:#165222;margin:0 0 8px;font-size:24px;}
                      p{color:#5A6B5F;line-height:1.5;font-size:15px;}
                      .brand{color:#1F6E2E;font-weight:800;letter-spacing:.6px;margin-bottom:14px;font-size:14px;}
                    </style></head>
                    <body><div class="card">
                      <div class="brand">🌿 PACHAPP</div>
                      <div class="badge">✓</div>
                      <h1>Email Verified!</h1>
                      <p>Thank you, <strong>%s</strong>.<br>Your email <strong>%s</strong> is now verified.</p>
                      <p>You can return to the PACHAPP tab/app — it will load your dashboard automatically.</p>
                    </div></body></html>
                    """.formatted(user.getFullName(), user.getEmail());
            return ResponseEntity.ok(html);
        } catch (Exception ex) {
            String html = """
                    <!DOCTYPE html>
                    <html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
                    <title>PACHAPP • Verification Failed</title>
                    <style>
                      body{margin:0;font-family:Arial,sans-serif;background:#F3F7F3;display:flex;min-height:100vh;align-items:center;justify-content:center;padding:20px;}
                      .card{background:#fff;max-width:420px;width:100%%;border-radius:20px;padding:32px;text-align:center;border:1px solid #F3C6C6;}
                      .badge{width:64px;height:64px;border-radius:50%%;background:#FDECEC;color:#8B1E1E;font-size:30px;display:flex;align-items:center;justify-content:center;margin:0 auto 16px;}
                      h1{color:#8B1E1E;margin:0 0 8px;font-size:22px;}
                      p{color:#5A6B5F;line-height:1.5;font-size:15px;}
                    </style></head>
                    <body><div class="card">
                      <div class="badge">!</div>
                      <h1>Verification Link Issue</h1>
                      <p>%s</p>
                      <p>Please return to PACHAPP and tap <strong>Resend Verification Email</strong>.</p>
                    </div></body></html>
                    """.formatted(ex.getMessage());
            return ResponseEntity.badRequest().body(html);
        }
    }

    @GetMapping("/verification-status")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Poll email verification status; promotes pending token to full household JWT once verified")
    public VerificationStatusResponse verificationStatus(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        return authService.checkVerificationStatus(userId);
    }

    @PostMapping("/verify-code")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Verify email using the 6-digit code sent in the verification email")
    public AuthResponse verifyCode(Authentication auth, @Valid @RequestBody VerifyCodeRequest request) {
        Long userId = (Long) auth.getPrincipal();
        return authService.verifyByCode(userId, request.code());
    }

    @PostMapping("/resend-verification")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Resend verification email and 6-digit code")
    public Map<String, String> resendVerification(Authentication auth) {
        Long userId = (Long) auth.getPrincipal();
        authService.resendVerification(userId);
        return Map.of("message", "Verification email sent.");
    }

    @PatchMapping("/pending-email")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Change email address while waiting for email verification and send a new link")
    public AuthResponse updatePendingEmail(Authentication auth,
                                           @Valid @RequestBody UpdatePendingEmailRequest request) {
        Long userId = (Long) auth.getPrincipal();
        return authService.updatePendingEmail(userId, request.email());
    }

    @PostMapping("/forgot-password")
    @Operation(summary = "Send a 6-digit password reset code to email")
    public Map<String, String> forgotPassword(@Valid @RequestBody ForgotPasswordRequest request) {
        passwordResetService.requestReset(request.email());
        return Map.of("message", "If an account exists for that email, a reset code has been sent.");
    }

    @PostMapping("/reset-password")
    @Operation(summary = "Reset password using the 6-digit email reset code")
    public Map<String, String> resetPassword(@Valid @RequestBody ResetPasswordRequest request) {
        passwordResetService.resetPassword(request.email(), request.code(), request.newPassword());
        return Map.of("message", "Password reset successfully. You can now sign in.");
    }

    @PostMapping("/change-password")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Change password for the authenticated user")
    public Map<String, String> changePassword(Authentication auth,
                                              @Valid @RequestBody ChangePasswordRequest request) {
        Long userId = (Long) auth.getPrincipal();
        authService.changePassword(userId, request);
        return Map.of("message", "Password updated successfully.");
    }
}
