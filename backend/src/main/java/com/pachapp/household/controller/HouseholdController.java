package com.pachapp.household.controller;

import com.pachapp.household.dto.HouseholdDtos.*;
import com.pachapp.household.service.HouseholdService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/household")
@SecurityRequirement(name = "BearerAuth")
@Tag(name = "Household App", description = "Endpoints powering the PachApp Household Flutter mobile app")
public class HouseholdController {

    private final HouseholdService householdService;

    public HouseholdController(HouseholdService householdService) {
        this.householdService = householdService;
    }

    @GetMapping("/me/dashboard")
    @Operation(summary = "Home screen dashboard (greeting, plastic alert, next pickup, wallet summary)")
    public DashboardResponse getDashboard(Authentication auth) {
        return householdService.getDashboard(userId(auth));
    }

    @GetMapping("/me/profile")
    @Operation(summary = "Household profile, House QR code, fee status, and local body support details")
    public ProfileResponse getProfile(Authentication auth) {
        return householdService.getProfile(userId(auth));
    }

    @PatchMapping("/me/profile")
    @Operation(summary = "Update household name, phone number, house number, and locality")
    public ProfileResponse updateProfile(Authentication auth,
                                         @Valid @RequestBody UpdateProfileRequest request) {
        return householdService.updateProfile(userId(auth), request);
    }

    @PatchMapping("/me/language")
    @Operation(summary = "Persist preferred UI language (en or ml)")
    public Map<String, String> updateLanguage(Authentication auth,
                                              @Valid @RequestBody LanguageUpdateRequest request) {
        return householdService.updateLanguage(userId(auth), request.language());
    }

    @GetMapping("/me/pickups/slots")
    @Operation(summary = "Get available reschedule dates and time slots")
    public RescheduleSlotsResponse getRescheduleSlots(Authentication auth) {
        return householdService.getRescheduleSlots(userId(auth));
    }

    @PostMapping("/me/pickups/{scheduleId}/confirm-availability")
    @Operation(summary = "Confirm household availability for the next scheduled pickup")
    public NextPickupDto confirmAvailability(Authentication auth, @PathVariable Long scheduleId) {
        return householdService.confirmAvailability(userId(auth), scheduleId);
    }

    @PostMapping("/me/pickups/{scheduleId}/reschedule")
    @Operation(summary = "Reschedule pickup date/time slot with optional worker note")
    public NextPickupDto reschedulePickup(Authentication auth,
                                          @PathVariable Long scheduleId,
                                          @Valid @RequestBody RescheduleRequest request) {
        return householdService.reschedulePickup(userId(auth), scheduleId, request);
    }

    @GetMapping("/me/history")
    @Operation(summary = "Get 3-month plastic usage analytics and past pickup records")
    public HistoryResponse getHistory(Authentication auth) {
        return householdService.getHistory(userId(auth));
    }

    @GetMapping("/me/wallet")
    @Operation(summary = "Get reward wallet balance, active partners, and recent credits/debits")
    public WalletResponse getWallet(Authentication auth) {
        return householdService.getWallet(userId(auth));
    }

    @GetMapping("/me/wallet/transactions")
    @Operation(summary = "Get complete reward wallet transaction ledger")
    public List<WalletTransactionDto> getTransactions(Authentication auth) {
        return householdService.getAllTransactions(userId(auth));
    }

    @PostMapping("/me/vouchers/redeem")
    @Operation(summary = "Redeem tokens for a discount voucher QR & 6-digit backup code")
    public VoucherDto redeemVoucher(Authentication auth,
                                    @Valid @RequestBody RedeemVoucherRequest request) {
        return householdService.redeemVoucher(userId(auth), request);
    }

    @GetMapping("/me/vouchers")
    @Operation(summary = "List saved vouchers (active, redeemed, expired)")
    public List<VoucherDto> getVouchers(Authentication auth) {
        return householdService.getVouchers(userId(auth));
    }

    @GetMapping("/me/notifications")
    @Operation(summary = "List household notifications")
    public List<NotificationDto> getNotifications(Authentication auth) {
        return householdService.getNotifications(userId(auth));
    }

    @PatchMapping("/me/notifications/{id}/read")
    @Operation(summary = "Mark a notification as read")
    public Map<String, String> markRead(Authentication auth, @PathVariable Long id) {
        householdService.markNotificationRead(userId(auth), id);
        return Map.of("status", "read");
    }

    @PatchMapping("/me/notifications/read-all")
    @Operation(summary = "Mark all notifications as read")
    public Map<String, String> markAllRead(Authentication auth) {
        householdService.markAllNotificationsRead(userId(auth));
        return Map.of("status", "all_read");
    }

    @GetMapping("/me/support")
    @Operation(summary = "Get local body support contacts and household support tickets")
    public SupportOverviewResponse getSupport(Authentication auth) {
        return householdService.getSupport(userId(auth));
    }

    @PostMapping("/me/support/tickets")
    @Operation(summary = "Submit a support request to the local body")
    public SupportTicketDto createSupportTicket(Authentication auth,
                                                @Valid @RequestBody CreateSupportTicketRequest request) {
        return householdService.createSupportTicket(userId(auth), request);
    }

    @GetMapping("/me/fees")
    @Operation(summary = "Get monthly waste fee status and payment receipt history")
    public FeeOverviewResponse getFees(Authentication auth) {
        return householdService.getFeeOverview(userId(auth));
    }

    private Long userId(Authentication auth) {
        return (Long) auth.getPrincipal();
    }
}
