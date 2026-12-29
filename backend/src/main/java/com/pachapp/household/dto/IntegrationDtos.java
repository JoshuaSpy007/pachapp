package com.pachapp.household.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

public final class IntegrationDtos {

    private IntegrationDtos() {}

    public record UpsertWardRequest(
            @NotBlank String code,
            @NotBlank String name,
            @NotBlank String localBodyName,
            @NotBlank String district,
            BigDecimal plasticLimit3mKg,
            BigDecimal monthlyFeeAmount,
            String supportPhone,
            String supportEmail,
            String officeHours,
            String officeAddress,
            Boolean active
    ) {}

    public record UpsertWorkerRequest(
            @NotBlank String workerCode,
            @NotBlank String displayName,
            String phone,
            String wardCode,
            Boolean active
    ) {}

    public record UpsertPartnerRequest(
            @NotBlank String code,
            @NotBlank String name,
            String nameMl,
            @NotBlank String subtitle,
            String subtitleMl,
            String iconKey,
            String category,
            Long minTokens,
            Long maxTokens,
            Integer voucherValidityDays,
            Boolean active,
            Integer displayOrder
    ) {}

    public record UpdateHouseholdStatusRequest(
            Boolean verified,
            Boolean monthlyFeePaid,
            LocalDate feePaidUntil,
            String assignedWorkerCode
    ) {}

    public record CreateScheduleRequest(
            @NotBlank String houseQrCode,
            String workerCode,
            @NotNull LocalDate scheduledDate,
            @NotBlank String timeSlot,
            String externalRefId
    ) {}

    public record SubmitPickupRequest(
            @NotBlank String houseQrCode,
            String workerCode,
            Long scheduleId,
            LocalDate pickupDate,
            String summaryText,
            BigDecimal weightKg,
            BigDecimal plasticWeightKg,
            Integer bottleCount,
            Integer coverCount,
            String verificationSource,
            String photoUrl,
            Long tokensAwarded,
            Boolean autoApprove,
            String externalRefId
    ) {}

    public record ReviewPickupRequest(
            @NotBlank String status, // APPROVED or REJECTED
            Long tokensAwarded,
            String reviewedBy,
            String reviewNote
    ) {}

    public record AiAnalysisRequest(
            BigDecimal plasticWeightKg,
            BigDecimal weightKg,
            Integer bottleCount,
            Integer coverCount,
            String summaryText,
            Long suggestedTokens,
            String photoUrl
    ) {}

    public record PushNotificationRequest(
            @NotBlank String houseQrCode,
            @NotBlank String title,
            String titleMl,
            @NotBlank String message,
            String messageMl,
            String type
    ) {}

    public record UpdateConfigRequest(
            @NotBlank String value,
            String description
    ) {}

    public record PartnerVoucherLookupRequest(
            String voucherCode,
            String backupCode
    ) {}

    public record PartnerVoucherRedeemRequest(
            String voucherCode,
            String backupCode,
            String partnerRef
    ) {}

    public record ResolveTicketRequest(
            @NotBlank String status,
            String resolutionNote
    ) {}

    public record RecordFeePaymentRequest(
            @NotBlank String houseQrCode,
            @NotBlank String billingMonth, // YYYY-MM
            BigDecimal amountInr,
            String paymentMethod,
            String collectedBy,
            String receiptNumber
    ) {}

    public record WorkerHouseholdLookupResponse(
            Long householdId,
            String houseQrCode,
            String fullName,
            String phone,
            String houseNumber,
            String locality,
            String wardCode,
            String wardName,
            boolean verified,
            boolean monthlyFeePaid,
            long tokenBalance,
            String assignedWorkerCode
    ) {}

    public record WorkerScheduleItemResponse(
            Long scheduleId,
            String houseQrCode,
            String householdName,
            String houseNumber,
            String locality,
            LocalDate scheduledDate,
            String timeSlot,
            String availabilityStatus,
            String householdNote
    ) {}

    public record VoucherVerificationResponse(
            boolean valid,
            String reason,
            Long voucherId,
            String partnerCode,
            String partnerName,
            String voucherCode,
            String backupCode,
            long tokensSpent,
            BigDecimal discountInr,
            String status,
            Instant expiresAt,
            String householdName,
            String houseNumber
    ) {}
}
