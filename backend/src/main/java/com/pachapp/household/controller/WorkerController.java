package com.pachapp.household.controller;

import com.pachapp.household.dto.WorkerDtos.*;
import com.pachapp.household.service.WorkerService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/worker/me")
@SecurityRequirement(name = "BearerAuth")
@Tag(name = "Worker App", description = "Authenticated APIs for Green Army workers (login-only accounts provisioned by IT Officers)")
public class WorkerController {

    private final WorkerService workerService;

    public WorkerController(WorkerService workerService) {
        this.workerService = workerService;
    }

    @GetMapping("/dashboard")
    @Operation(summary = "Worker home dashboard: today's task, monthly target, bonus tokens, unread messages")
    public WorkerDashboardDto dashboard(Authentication auth) {
        return workerService.getDashboard((Long) auth.getPrincipal());
    }

    @GetMapping("/bonuses")
    @Operation(summary = "Worker monthly incentive and earnings breakdown")
    public WorkerBonusSummaryDto bonuses(Authentication auth) {
        return workerService.getBonuses((Long) auth.getPrincipal());
    }

    @GetMapping("/history")
    @Operation(summary = "Worker collection history (filter: ALL, VERIFIED, FLAGGED)")
    public List<WorkerHistoryItemDto> history(Authentication auth,
                                              @RequestParam(defaultValue = "ALL") String filter) {
        return workerService.getHistory((Long) auth.getPrincipal(), filter);
    }

    @GetMapping("/calendar")
    @Operation(summary = "Worker assigned tasks and ward house count")
    public WorkerCalendarDto calendar(Authentication auth) {
        return workerService.getCalendar((Long) auth.getPrincipal());
    }

    @GetMapping("/messages")
    @Operation(summary = "Worker inbox messages and sent broadcasts")
    public List<WorkerMessageDto> messages(Authentication auth) {
        return workerService.getMessages((Long) auth.getPrincipal());
    }

    @PostMapping("/broadcast")
    @Operation(summary = "Broadcast a pickup alert to all households in the worker's ward")
    public BroadcastAlertResponse broadcast(Authentication auth,
                                            @Valid @RequestBody BroadcastAlertRequest request) {
        return workerService.broadcastPickupAlert((Long) auth.getPrincipal(), request);
    }

    @GetMapping("/households/{houseQrCode}")
    @Operation(summary = "Verify a household by scanning its House QR code")
    public WorkerHouseholdScanDto lookupHousehold(Authentication auth, @PathVariable String houseQrCode) {
        return workerService.lookupHouseholdByQr((Long) auth.getPrincipal(), houseQrCode);
    }

    @PostMapping("/collect")
    @Operation(summary = "Submit a verified waste pickup collection (credits pending IT Officer approval)")
    public CollectWasteResponse collect(Authentication auth,
                                        @Valid @RequestBody CollectWasteRequest request) {
        return workerService.collectWaste((Long) auth.getPrincipal(), request);
    }

    @GetMapping("/profile")
    @Operation(summary = "Worker profile, monthly stats, and local body support contact")
    public WorkerProfileDto profile(Authentication auth) {
        return workerService.getProfile((Long) auth.getPrincipal());
    }

    @PatchMapping("/language")
    @Operation(summary = "Update worker preferred language (en / ml)")
    public Map<String, String> updateLanguage(Authentication auth, @RequestBody Map<String, String> body) {
        workerService.updateLanguage((Long) auth.getPrincipal(), body.getOrDefault("language", "en"));
        return Map.of("language", body.getOrDefault("language", "en"));
    }
}
