package com.pachapp.household.dto;

import jakarta.validation.constraints.NotBlank;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

public final class WorkerDtos {

    private WorkerDtos() {}

    public record WorkerDashboardDto(
            Long workerId,
            String workerCode,
            String fullName,
            String email,
            String wardName,
            String localBodyName,
            String preferredLanguage,
            // Today's task
            String todayLocality,
            long todayHousesCount,
            String todayTimeSlot,
            long todayAvailableCount,
            long todayRescheduledCount,
            // Monthly target
            long housesCompletedThisMonth,
            long monthlyTargetHouses,
            long bonusTokens,
            BigDecimal bonusInr,
            long unreadMessagesCount
    ) {}

    public record WorkerEarningItemDto(
            Long pickupId,
            String houseLabel,
            LocalDate pickupDate,
            String status,
            String verificationSource,
            long bonusTokens
    ) {}

    public record WorkerBonusSummaryDto(
            String periodLabel,
            long totalTokens,
            BigDecimal totalInr,
            int tokensPerRupee,
            long verifiedTokens,
            long pendingTokens,
            String localBodyName,
            List<WorkerEarningItemDto> recentEarnings
    ) {}

    public record WorkerHistoryItemDto(
            Long pickupId,
            String houseLabel,
            LocalDate pickupDate,
            String summaryText,
            BigDecimal weightKg,
            int bottleCount,
            int coverCount,
            String sackType,
            String status,
            String verificationSource,
            long bonusTokens,
            long houseTokens,
            boolean hasScaleProof,
            Instant createdAt
    ) {}

    public record WorkerCalendarTaskDto(
            Long id,
            String title,
            String ward,
            String scheduleLabel,
            String targetText,
            String status
    ) {}

    public record WorkerCalendarDto(
            String wardName,
            long wardHouseCount,
            List<WorkerCalendarTaskDto> tasks
    ) {}

    public record WorkerMessageDto(
            Long id,
            String senderType,
            String senderName,
            String body,
            String bodyMl,
            boolean read,
            Instant createdAt
    ) {}

    public record BroadcastAlertRequest(
            @NotBlank String pickupDate,
            @NotBlank String timeSlot,
            @NotBlank String message,
            String note,
            boolean includeMalayalam
    ) {}

    public record BroadcastAlertResponse(
            long householdsNotified,
            String message
    ) {}

    public record WorkerHouseholdScanDto(
            Long householdId,
            String houseQrCode,
            String houseNumber,
            String ownerName,
            String locality,
            String wardName,
            boolean verified
    ) {}

    public record CollectWasteRequest(
            @NotBlank String houseQrCode,
            int bottleCount,
            int coverCount,
            String sackType,
            BigDecimal aiEstimatedKg,
            BigDecimal actualWeightKg,
            boolean hasScaleProof,
            String note
    ) {}

    public record CollectWasteResponse(
            Long pickupId,
            String houseLabel,
            String ownerName,
            LocalDate pickupDate,
            long houseTokens,
            BigDecimal houseInr,
            long workerBonusTokens,
            BigDecimal workerBonusInr,
            BigDecimal weightKg,
            boolean hasScaleProof,
            String status
    ) {}

    public record WorkerProfileDto(
            Long workerId,
            String workerCode,
            String fullName,
            String email,
            String phone,
            String wardName,
            String localBodyName,
            String vehicleId,
            String supportPhone,
            String supportEmail,
            long bonusTokens,
            BigDecimal bonusInr,
            long housesThisMonth,
            String preferredLanguage
    ) {}
}
