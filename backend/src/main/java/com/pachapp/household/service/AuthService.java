package com.pachapp.household.service;

import com.pachapp.household.dto.HouseholdDtos.*;
import com.pachapp.household.entity.Household;
import com.pachapp.household.entity.Role;
import com.pachapp.household.entity.User;
import com.pachapp.household.entity.Ward;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.HouseholdRepository;
import com.pachapp.household.repository.UserRepository;
import com.pachapp.household.repository.WardRepository;
import com.pachapp.household.security.JwtService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Optional;

@Service
public class AuthService {

    private static final String QR_CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private final SecureRandom random = new SecureRandom();

    private final UserRepository userRepo;
    private final HouseholdRepository householdRepo;
    private final WardRepository wardRepo;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final EmailVerificationService emailVerificationService;

    public AuthService(UserRepository userRepo,
                       HouseholdRepository householdRepo,
                       WardRepository wardRepo,
                       PasswordEncoder passwordEncoder,
                       JwtService jwtService,
                       EmailVerificationService emailVerificationService) {
        this.userRepo = userRepo;
        this.householdRepo = householdRepo;
        this.wardRepo = wardRepo;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
        this.emailVerificationService = emailVerificationService;
    }

    @Transactional
    public AuthResponse register(RegisterRequest req) {
        String email = blankToNull(req.email());
        String phone = blankToNull(req.phone());
        if (email == null && phone == null) {
            throw ApiException.badRequest("Please provide either an email address or a phone number.");
        }
        if (email != null && userRepo.existsByEmailIgnoreCase(email)) {
            throw ApiException.conflict("An account with this email already exists.");
        }
        if (phone != null && userRepo.existsByPhone(phone)) {
            throw ApiException.conflict("An account with this phone number already exists.");
        }

        Ward ward = resolveOrCreateWard(req);

        User user = new User();
        user.setFullName(req.fullName().trim());
        user.setEmail(email != null ? email.toLowerCase() : null);
        user.setPhone(phone);
        user.setPasswordHash(passwordEncoder.encode(req.password()));
        user.setRole(Role.HOUSEHOLD);
        user.setPreferredLanguage(normalizeLang(req.preferredLanguage()));
        user.setActive(true);
        // Require email verification whenever an email address is provided
        user.setEmailVerified(email == null);
        user.setCreatedAt(Instant.now());
        user.setUpdatedAt(Instant.now());
        user = userRepo.save(user);

        Household hh = new Household();
        hh.setUser(user);
        hh.setWard(ward);
        hh.setHouseNumber(req.houseNumber().trim());
        hh.setLocality(req.locality().trim());
        hh.setHouseQrCode(generateUniqueHouseQrCode());
        hh.setVerified(false);
        hh.setMonthlyFeePaid(false);
        hh.setTokenBalance(0L);
        hh.setCreatedAt(Instant.now());
        hh.setUpdatedAt(Instant.now());
        hh = householdRepo.save(hh);

        if (email != null) {
            emailVerificationService.issueAndSendVerification(user);
            String pendingToken = jwtService.generatePendingVerificationToken(user.getId(), user.getEmail());
            return new AuthResponse(
                    null,
                    Role.PENDING_VERIFICATION.name(),
                    user.getId(),
                    hh.getId(),
                    user.getFullName(),
                    hh.getHouseQrCode(),
                    user.getPreferredLanguage(),
                    true,
                    user.getEmail(),
                    pendingToken
            );
        }

        return issueFullAuthResponse(user, hh);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest req) {
        String id = req.identifier().trim();
        Optional<User> maybeUser = id.contains("@")
                ? userRepo.findByEmailIgnoreCase(id)
                : userRepo.findByPhone(id);
        if (maybeUser.isEmpty()) {
            maybeUser = userRepo.findByEmailIgnoreCase(id);
        }

        User user = maybeUser.orElseThrow(() -> ApiException.unauthorized("Invalid credentials."));
        if (!user.isActive()) {
            throw ApiException.forbidden("This account is disabled.");
        }
        if (!passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw ApiException.unauthorized("Invalid credentials.");
        }

        Household hh = householdRepo.findByUserId(user.getId()).orElse(null);

        if (user.getEmail() != null && !user.isEmailVerified()) {
            String pendingToken = jwtService.generatePendingVerificationToken(user.getId(), user.getEmail());
            return new AuthResponse(
                    null,
                    Role.PENDING_VERIFICATION.name(),
                    user.getId(),
                    hh != null ? hh.getId() : null,
                    user.getFullName(),
                    hh != null ? hh.getHouseQrCode() : null,
                    user.getPreferredLanguage(),
                    true,
                    user.getEmail(),
                    pendingToken
            );
        }

        return issueFullAuthResponse(user, hh);
    }

    @Transactional(readOnly = true)
    public VerificationStatusResponse checkVerificationStatus(Long userId) {
        User user = userRepo.findById(userId).orElseThrow(() -> ApiException.notFound("User not found."));
        if (!user.isEmailVerified()) {
            return new VerificationStatusResponse(false, user.getEmail(), null);
        }
        Household hh = householdRepo.findByUserId(user.getId()).orElse(null);
        return new VerificationStatusResponse(true, user.getEmail(), issueFullAuthResponse(user, hh));
    }

    @Transactional
    public void resendVerification(Long userId) {
        User user = userRepo.findById(userId).orElseThrow(() -> ApiException.notFound("User not found."));
        emailVerificationService.issueAndSendVerification(user);
    }

    @Transactional
    public AuthResponse updatePendingEmail(Long userId, String newEmail) {
        String cleaned = blankToNull(newEmail);
        if (cleaned == null || !cleaned.contains("@")) {
            throw ApiException.badRequest("Please enter a valid email address.");
        }
        String normalized = cleaned.toLowerCase();
        User user = userRepo.findById(userId).orElseThrow(() -> ApiException.notFound("User not found."));
        if (user.isEmailVerified()) {
            throw ApiException.badRequest("Email is already verified.");
        }
        Optional<User> conflict = userRepo.findByEmailIgnoreCase(normalized);
        if (conflict.isPresent() && !conflict.get().getId().equals(user.getId())) {
            throw ApiException.conflict("An account with this email already exists.");
        }

        user.setEmail(normalized);
        user.setUpdatedAt(Instant.now());
        user = userRepo.save(user);

        emailVerificationService.issueAndSendVerification(user);
        Household hh = householdRepo.findByUserId(user.getId()).orElse(null);
        String pendingToken = jwtService.generatePendingVerificationToken(user.getId(), user.getEmail());

        return new AuthResponse(
                null,
                Role.PENDING_VERIFICATION.name(),
                user.getId(),
                hh != null ? hh.getId() : null,
                user.getFullName(),
                hh != null ? hh.getHouseQrCode() : null,
                user.getPreferredLanguage(),
                true,
                user.getEmail(),
                pendingToken
        );
    }

    @Transactional
    public AuthResponse verifyByCode(Long userId, String code) {
        User user = emailVerificationService.verifyByCode(userId, code);
        Household hh = householdRepo.findByUserId(user.getId()).orElse(null);
        return issueFullAuthResponse(user, hh);
    }

    private AuthResponse issueFullAuthResponse(User user, Household hh) {
        String subject = user.getEmail() != null ? user.getEmail() : user.getPhone();
        String jwt = jwtService.generateToken(user.getId(), subject, user.getRole());
        return new AuthResponse(
                jwt,
                user.getRole().name(),
                user.getId(),
                hh != null ? hh.getId() : null,
                user.getFullName(),
                hh != null ? hh.getHouseQrCode() : null,
                user.getPreferredLanguage(),
                false,
                user.getEmail(),
                null
        );
    }

    @Transactional
    public void changePassword(Long userId, ChangePasswordRequest req) {
        User user = userRepo.findById(userId).orElseThrow(() -> ApiException.notFound("User not found."));
        if (!passwordEncoder.matches(req.currentPassword(), user.getPasswordHash())) {
            throw ApiException.badRequest("Current password is incorrect.");
        }
        user.setPasswordHash(passwordEncoder.encode(req.newPassword()));
        user.setUpdatedAt(Instant.now());
        userRepo.save(user);
    }

    private Ward resolveOrCreateWard(RegisterRequest req) {
        if (req.wardId() != null) {
            return wardRepo.findById(req.wardId())
                    .orElseThrow(() -> ApiException.badRequest("Selected ward does not exist."));
        }
        String code = blankToNull(req.wardCode());
        if (code != null) {
            Optional<Ward> existing = wardRepo.findByCodeIgnoreCase(code);
            if (existing.isPresent()) {
                return existing.get();
            }
        }
        String wardName = blankToNull(req.wardName());
        String localBody = blankToNull(req.localBodyName());
        String district = blankToNull(req.district());
        if (wardName == null || localBody == null || district == null) {
            throw ApiException.badRequest("Please select an existing ward or provide ward name, local body, and district.");
        }
        String generatedCode = code != null ? code.toUpperCase() : buildWardCode(localBody, wardName);
        return wardRepo.findByCodeIgnoreCase(generatedCode).orElseGet(() -> {
            Ward w = new Ward();
            w.setCode(generatedCode);
            w.setName(wardName);
            w.setLocalBodyName(localBody);
            w.setDistrict(district);
            w.setPlasticLimit3mKg(new BigDecimal("4.00"));
            w.setMonthlyFeeAmount(new BigDecimal("50.00"));
            w.setActive(true);
            w.setCreatedAt(Instant.now());
            w.setUpdatedAt(Instant.now());
            return wardRepo.save(w);
        });
    }

    private String buildWardCode(String localBody, String wardName) {
        String lb = localBody.replaceAll("[^A-Za-z0-9]", "").toUpperCase();
        String wn = wardName.replaceAll("[^A-Za-z0-9]", "").toUpperCase();
        String prefix = lb.length() > 4 ? lb.substring(0, 4) : lb;
        String suffix = wn.length() > 6 ? wn.substring(0, 6) : wn;
        return prefix + "-" + suffix + "-" + (10 + random.nextInt(89));
    }

    private String generateUniqueHouseQrCode() {
        for (int attempt = 0; attempt < 20; attempt++) {
            StringBuilder sb = new StringBuilder("PACH-HH-");
            for (int i = 0; i < 8; i++) {
                sb.append(QR_CHARS.charAt(random.nextInt(QR_CHARS.length())));
            }
            String candidate = sb.toString();
            if (householdRepo.findByHouseQrCodeIgnoreCase(candidate).isEmpty()) {
                return candidate;
            }
        }
        throw new IllegalStateException("Unable to generate unique House QR code");
    }

    private static String blankToNull(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        return val.trim();
    }

    public static String normalizeLang(String lang) {
        if (lang != null && lang.trim().equalsIgnoreCase("ml")) return "ml";
        return "en";
    }
}
