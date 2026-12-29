package com.pachapp.household.controller;

import com.pachapp.household.dto.HouseholdDtos.*;
import com.pachapp.household.dto.IntegrationDtos.*;
import com.pachapp.household.entity.AppConfig;
import com.pachapp.household.service.AppConfigService;
import com.pachapp.household.service.IntegrationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/integration")
@SecurityRequirement(name = "IntegrationApiKey")
@SecurityRequirement(name = "BearerAuth")
@Tag(name = "Inter-Module Integration", description = "Service-to-service APIs for connecting Worker, Admin/Local Body, Partner Store/KSEB, and AI Vision modules")
public class IntegrationController {

    private final IntegrationService integrationService;
    private final AppConfigService configService;

    public IntegrationController(IntegrationService integrationService, AppConfigService configService) {
        this.integrationService = integrationService;
        this.configService = configService;
    }

    // ---- Admin / Local Body Module ----
    @PostMapping("/wards")
    @Operation(summary = "[Admin] Create or update a ward, plastic limit, monthly fee, and support contact")
    public WardSummary upsertWard(@Valid @RequestBody UpsertWardRequest request) {
        return integrationService.upsertWard(request);
    }

    @PostMapping("/workers")
    @Operation(summary = "[Admin] Create or update a waste collection worker")
    public WorkerSummary upsertWorker(@Valid @RequestBody UpsertWorkerRequest request) {
        return integrationService.upsertWorker(request);
    }

    @PostMapping("/partners")
    @Operation(summary = "[Admin] Create or update a reward redemption partner (e.g., KSEB, Supplyco, Ration Shop)")
    public RewardPartnerDto upsertPartner(@Valid @RequestBody UpsertPartnerRequest request) {
        return integrationService.upsertPartner(request);
    }

    @PutMapping("/config/{key}")
    @Operation(summary = "[Admin] Update operational config (tokens_per_rupee, min_redeem_tokens, etc.)")
    public AppConfig updateConfig(@PathVariable String key, @Valid @RequestBody UpdateConfigRequest request) {
        return configService.upsert(key, request.value(), request.description());
    }

    @PutMapping("/households/{houseQrOrId}/status")
    @Operation(summary = "[Admin] Verify household, update monthly fee payment status, or assign worker")
    public WorkerHouseholdLookupResponse updateHouseholdStatus(@PathVariable String houseQrOrId,
                                                               @RequestBody UpdateHouseholdStatusRequest request) {
        return integrationService.updateHouseholdStatus(houseQrOrId, request);
    }

    @PostMapping("/pickups/{pickupId}/review")
    @Operation(summary = "[Admin] Approve or reject a pickup record (approving atomically credits tokens)")
    public PickupRecordDto reviewPickup(@PathVariable Long pickupId,
                                        @Valid @RequestBody ReviewPickupRequest request) {
        return integrationService.reviewPickup(pickupId, request);
    }

    @PostMapping("/notifications")
    @Operation(summary = "[Admin/External] Send a bilingual notification to a household")
    public NotificationDto pushNotification(@Valid @RequestBody PushNotificationRequest request) {
        return integrationService.pushNotification(request);
    }

    @GetMapping("/support/tickets")
    @Operation(summary = "[Admin] List household support tickets (optionally filtered by status)")
    public List<SupportTicketDto> listTickets(@RequestParam(required = false) String status) {
        return integrationService.listSupportTickets(status);
    }

    @PatchMapping("/support/tickets/{id}")
    @Operation(summary = "[Admin] Update or resolve a support ticket")
    public SupportTicketDto resolveTicket(@PathVariable Long id,
                                          @Valid @RequestBody ResolveTicketRequest request) {
        return integrationService.resolveSupportTicket(id, request);
    }

    @PostMapping("/fees")
    @Operation(summary = "[Admin/Worker] Record a monthly waste fee payment and generate receipt")
    public FeePaymentDto recordFee(@Valid @RequestBody RecordFeePaymentRequest request) {
        return integrationService.recordFeePayment(request);
    }

    // ---- Worker / Waste Collector Module ----
    @GetMapping("/worker/households/{houseQrCode}")
    @Operation(summary = "[Worker] Look up household details when scanning House QR Code")
    public WorkerHouseholdLookupResponse lookupByQr(@PathVariable String houseQrCode) {
        return integrationService.lookupHouseholdByQr(houseQrCode);
    }

    @GetMapping("/worker/{workerCode}/schedules")
    @Operation(summary = "[Worker] Fetch assigned upcoming pickups including household availability & notes")
    public List<WorkerScheduleItemResponse> workerSchedules(@PathVariable String workerCode) {
        return integrationService.getWorkerSchedules(workerCode);
    }

    @PostMapping("/worker/schedules")
    @Operation(summary = "[Worker/Admin] Schedule the next waste pickup for a household")
    public NextPickupDto createSchedule(@Valid @RequestBody CreateScheduleRequest request) {
        return integrationService.createOrUpdateSchedule(request);
    }

    @PostMapping("/worker/pickups")
    @Operation(summary = "[Worker] Submit a collected waste pickup (idempotent via externalRefId)")
    public PickupRecordDto submitPickup(@Valid @RequestBody SubmitPickupRequest request) {
        return integrationService.submitPickup(request);
    }

    // ---- AI Vision / Scale Detection Module ----
    @PostMapping("/ai/pickups/{pickupId}/analysis")
    @Operation(summary = "[AI Model] Attach plastic weight, bottle/cover counts, and suggested tokens to a pickup")
    public PickupRecordDto applyAiAnalysis(@PathVariable Long pickupId,
                                           @Valid @RequestBody AiAnalysisRequest request) {
        return integrationService.applyAiAnalysis(pickupId, request);
    }

    // ---- Partner / Store / KSEB Module ----
    @PostMapping("/partner/vouchers/verify")
    @Operation(summary = "[Partner] Validate a household voucher QR payload or 6-digit backup code")
    public VoucherVerificationResponse verifyVoucher(@RequestBody PartnerVoucherLookupRequest request) {
        return integrationService.verifyVoucher(request);
    }

    @PostMapping("/partner/vouchers/redeem")
    @Operation(summary = "[Partner] Redeem a validated voucher at checkout/bill counter")
    public VoucherVerificationResponse redeemVoucher(@RequestBody PartnerVoucherRedeemRequest request) {
        return integrationService.redeemPartnerVoucher(request);
    }
}
