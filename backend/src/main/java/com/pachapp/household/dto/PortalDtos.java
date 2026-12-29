package com.pachapp.household.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

public class PortalDtos {

    public record PortalLoginRequest(
            @NotBlank String username,
            @NotBlank String password
    ) {}

    public record PortalUserDto(
            Long userId,
            String username,
            String name,
            String role,
            String scope,
            String district,
            Long localBodyId,
            String localBodyCode,
            String localBodyName
    ) {}

    public record PortalLoginResponse(
            String token,
            PortalUserDto user
    ) {}

    // ---- IT Professional DTOs ----
    public record ItOverviewDto(
            long todayPickups,
            BigDecimal yesterdayKg,
            long pendingCount,
            long flagCount,
            long warningCount,
            WorkerLeaderboardItemDto topWorker
    ) {}

    public record PortalHouseholdItemDto(
            Long id,
            String houseCode,
            String owner,
            String ward,
            String locality,
            String phone,
            String email,
            String status,
            String qr,
            boolean monthlyFeePaid,
            Instant createdAt
    ) {}

    public record VerificationQueueItemDto(
            Long id,
            String pickupCode,
            String house,
            String owner,
            String reason,
            String worker,
            String aiKg,
            String workerKg,
            String note,
            String status,
            LocalDate pickupDate,
            long tokensAwarded,
            String photoUrl
    ) {}

    public record PortalReviewPickupRequest(
            @NotBlank String status,
            Long tokensAwarded,
            String reviewNote
    ) {}

    public record WorkerLeaderboardItemDto(
            Long id,
            String code,
            String name,
            String email,
            String phone,
            String ward,
            String vehicleId,
            long houses,
            BigDecimal kg,
            long bonuses,
            long edits,
            boolean highEditRate,
            boolean active
    ) {}

    public record CreatePortalWorkerRequest(
            @NotBlank String name,
            @NotBlank String email,
            @NotBlank String password,
            String phone,
            String ward,
            String vehicleId
    ) {}

    public record WorkerTaskDto(
            Long id,
            String code,
            Long workerId,
            String worker,
            String ward,
            String schedule,
            String target,
            Instant createdAt
    ) {}

    public record CreateWorkerTaskRequest(
            @NotNull Long workerId,
            @NotBlank String ward,
            @NotBlank String schedule,
            @NotBlank String target
    ) {}

    public record PlasticWarningItemDto(
            Long id,
            String house,
            String owner,
            String ward,
            String avgPlastic,
            String limit,
            BigDecimal plasticKg,
            BigDecimal limitKg,
            boolean notified
    ) {}

    public record PortalIssueItemDto(
            String id,
            Long ticketId,
            String escalationCode,
            String summary,
            String source,
            String status,
            boolean escalated,
            Instant createdAt
    ) {}

    public record CreateEscalationRequest(
            @NotBlank String type,
            @NotBlank String summary
    ) {}

    // ---- Shared Escalation DTO ----
    public record EscalationDto(
            Long id,
            String code,
            String district,
            String localBody,
            String type,
            String summary,
            String source,
            String status,
            String resolutionNote,
            Instant createdAt,
            Instant resolvedAt
    ) {}

    public record ResolveEscalationRequest(
            String resolutionNote
    ) {}

    // ---- District Admin DTOs ----
    public record DistrictOverviewDto(
            long localBodiesCount,
            long activeOfficersCount,
            long openEscalationsCount,
            BigDecimal totalDistrictPlasticKg
    ) {}

    public record LocalBodyDto(
            Long id,
            String code,
            String name,
            String type,
            String district,
            String officerName,
            String officerUsername,
            String status
    ) {}

    public record CreateLocalBodyRequest(
            @NotBlank String name,
            String code,
            @NotBlank String type,
            String officerName,
            @NotBlank String officerUsername,
            String officerPassword
    ) {}

    // ---- Super Admin DTOs ----
    public record SuperOverviewDto(
            long districtsCount,
            long districtAdminsCount,
            long openEscalationsCount,
            BigDecimal totalStatePlasticKg
    ) {}

    public record DistrictAdminDto(
            Long id,
            String code,
            String district,
            String name,
            String username,
            String status
    ) {}

    public record CreateDistrictAdminRequest(
            @NotBlank String district,
            @NotBlank String name,
            @NotBlank String username,
            String password
    ) {}
}
