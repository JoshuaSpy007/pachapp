package com.pachapp.household.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

public final class HouseholdDtos {

    private HouseholdDtos() {}

    // ---- Public & Config ----
    public record PublicConfigResponse(
            int tokensPerRupee,
            long minRedeemTokens,
            int defaultVoucherValidityDays,
            long defaultVoucherTokens,
            List<String> availableTimeSlots
    ) {}

    public record WardSummary(
            Long id,
            String code,
            String name,
            String localBodyName,
            String district,
            BigDecimal plasticLimit3mKg,
            BigDecimal monthlyFeeAmount,
            String supportPhone,
            String supportEmail,
            String officeHours,
            String officeAddress
    ) {}

    // ---- Auth ----
    public record RegisterRequest(
            @NotBlank @Size(min = 2, max = 150) String fullName,
            String email,
            String phone,
            @NotBlank @Size(min = 6, max = 100) String password,
            @NotBlank String houseNumber,
            @NotBlank String locality,
            Long wardId,
            String wardCode,
            String wardName,
            String localBodyName,
            String district,
            String preferredLanguage
    ) {}

    public record LoginRequest(
            @NotBlank String identifier,
            @NotBlank String password
    ) {}

    public record ChangePasswordRequest(
            @NotBlank String currentPassword,
            @NotBlank @Size(min = 6, max = 100) String newPassword
    ) {}

    public record AuthResponse(
            String token,
            String role,
            Long userId,
            Long householdId,
            String fullName,
            String houseQrCode,
            String preferredLanguage,
            boolean requiresEmailVerification,
            String email,
            String pendingToken
    ) {}

    public record VerifyCodeRequest(
            @NotBlank String code
    ) {}

    public record VerificationStatusResponse(
            boolean emailVerified,
            String email,
            AuthResponse auth
    ) {}

    public record UpdatePendingEmailRequest(
            @NotBlank String email
    ) {}

    public record ForgotPasswordRequest(
            @NotBlank String email
    ) {}

    public record ResetPasswordRequest(
            @NotBlank String email,
            @NotBlank String code,
            @NotBlank @Size(min = 6, max = 100) String newPassword
    ) {}

    public record UpdateProfileRequest(
            @NotBlank @Size(min = 2, max = 150) String fullName,
            String phone,
            @NotBlank @Size(max = 80) String houseNumber,
            @NotBlank @Size(max = 150) String locality
    ) {}

    public record LanguageUpdateRequest(
            @NotBlank String language
    ) {}

    // ---- Home Dashboard ----
    public record WorkerSummary(
            Long id,
            String workerCode,
            String displayName,
            String phone
    ) {}

    public record NextPickupDto(
            Long scheduleId,
            LocalDate scheduledDate,
            String timeSlot,
            String availabilityStatus,
            String householdNote,
            WorkerSummary worker
    ) {}

    public record PlasticAlertDto(
            boolean aboveLimit,
            BigDecimal currentMonthKg,
            BigDecimal total3MonthKg,
            BigDecimal wardLimitKg,
            String messageEn,
            String messageMl
    ) {}

    public record EcoImpactDto(
            BigDecimal totalWeightKg,
            BigDecimal totalPlasticKg,
            int totalBottles,
            int totalCovers,
            int totalPickups,
            BigDecimal estimatedCo2SavedKg
    ) {}

    public record DashboardResponse(
            String fullName,
            String initials,
            boolean verified,
            String houseNumber,
            String locality,
            String wardName,
            String localBodyName,
            String district,
            String preferredLanguage,
            long tokenBalance,
            BigDecimal rupeeValue,
            int tokensPerRupee,
            long unreadNotificationCount,
            PlasticAlertDto plasticAlert,
            NextPickupDto nextPickup,
            EcoImpactDto ecoImpact
    ) {}

    // ---- Pickup Slots & Reschedule ----
    public record RescheduleSlotsResponse(
            List<LocalDate> dates,
            List<String> timeSlots
    ) {}

    public record RescheduleRequest(
            LocalDate newDate,
            @NotBlank String timeSlot,
            @Size(max = 400) String note
    ) {}

    // ---- History ----
    public record MonthlyPlasticBar(
            String monthKey,
            String monthLabel,
            BigDecimal kg,
            String statusLevel // OK, NEAR, ABOVE
    ) {}

    public record PickupRecordDto(
            Long id,
            LocalDate pickupDate,
            String summaryText,
            BigDecimal weightKg,
            BigDecimal plasticWeightKg,
            int bottleCount,
            int coverCount,
            String verificationSource,
            String photoUrl,
            long tokensAwarded,
            String status,
            String reviewNote
    ) {}

    public record HistoryResponse(
            String houseNumber,
            String locality,
            String wardName,
            BigDecimal plasticLimit3mKg,
            boolean aboveLimit,
            List<MonthlyPlasticBar> monthlyUsage,
            List<PickupRecordDto> pastPickups
    ) {}

    // ---- Wallet & Vouchers ----
    public record RewardPartnerDto(
            Long id,
            String code,
            String name,
            String nameMl,
            String subtitle,
            String subtitleMl,
            String iconKey,
            String category,
            long minTokens,
            long maxTokens,
            int voucherValidityDays
    ) {}

    public record WalletTransactionDto(
            Long id,
            String type,
            long amountTokens,
            long balanceAfter,
            String description,
            String descriptionMl,
            String referenceType,
            Long referenceId,
            Instant createdAt
    ) {}

    public record WalletResponse(
            long tokenBalance,
            BigDecimal rupeeValue,
            int tokensPerRupee,
            long minRedeemTokens,
            boolean redeemUnlocked,
            List<RewardPartnerDto> partners,
            List<WalletTransactionDto> recentTransactions
    ) {}

    public record RedeemVoucherRequest(
            Long partnerId,
            String partnerCode,
            Long tokensToSpend
    ) {}

    public record VoucherDto(
            Long id,
            Long partnerId,
            String partnerCode,
            String partnerName,
            String partnerNameMl,
            String voucherCode,
            String backupCode,
            long tokensSpent,
            BigDecimal discountInr,
            String status,
            Instant expiresAt,
            Instant redeemedAt,
            Instant createdAt
    ) {}

    // ---- Profile ----
    public record ProfileResponse(
            Long userId,
            Long householdId,
            String fullName,
            String initials,
            String email,
            String phone,
            boolean verified,
            String houseNumber,
            String locality,
            String wardName,
            String localBodyName,
            String district,
            String houseQrCode,
            long tokenBalance,
            BigDecimal rupeeValue,
            BigDecimal monthlyFeeAmount,
            boolean monthlyFeePaid,
            LocalDate feePaidUntil,
            String preferredLanguage,
            WardSummary supportInfo
    ) {}

    // ---- Notifications ----
    public record NotificationDto(
            Long id,
            String title,
            String titleMl,
            String message,
            String messageMl,
            String type,
            boolean read,
            Instant createdAt
    ) {}

    // ---- Support ----
    public record CreateSupportTicketRequest(
            @NotBlank @Size(max = 200) String subject,
            @NotBlank @Size(max = 1500) String message
    ) {}

    public record SupportTicketDto(
            Long id,
            Long householdId,
            String wardName,
            String subject,
            String message,
            String status,
            String resolutionNote,
            Instant createdAt,
            Instant updatedAt
    ) {}

    public record SupportOverviewResponse(
            WardSummary wardSupport,
            List<SupportTicketDto> tickets
    ) {}

    // ---- Monthly Fee Payments / Receipts ----
    public record FeePaymentDto(
            Long id,
            String billingMonth,
            BigDecimal amountInr,
            String paymentMethod,
            String receiptNumber,
            String status,
            String collectedBy,
            Instant paidAt
    ) {}

    public record FeeOverviewResponse(
            BigDecimal monthlyFeeAmount,
            boolean currentMonthPaid,
            LocalDate feePaidUntil,
            String houseNumber,
            String wardName,
            String localBodyName,
            List<FeePaymentDto> payments
    ) {}
}
