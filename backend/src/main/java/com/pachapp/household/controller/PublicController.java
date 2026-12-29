package com.pachapp.household.controller;

import com.pachapp.household.dto.HouseholdDtos.PublicConfigResponse;
import com.pachapp.household.dto.HouseholdDtos.WardSummary;
import com.pachapp.household.repository.WardRepository;
import com.pachapp.household.service.AppConfigService;
import com.pachapp.household.service.HouseholdService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/public")
@Tag(name = "Public", description = "Public configuration and ward catalog for registration")
public class PublicController {

    private final WardRepository wardRepo;
    private final AppConfigService configService;
    private final HouseholdService householdService;

    public PublicController(WardRepository wardRepo,
                            AppConfigService configService,
                            HouseholdService householdService) {
        this.wardRepo = wardRepo;
        this.configService = configService;
        this.householdService = householdService;
    }

    @GetMapping("/health")
    @Operation(summary = "Check API health")
    public Map<String, String> health() {
        return Map.of("status", "UP", "module", "pachapp-household-backend");
    }

    @GetMapping("/wards")
    @Operation(summary = "List active wards available for household registration")
    public List<WardSummary> listWards() {
        return wardRepo.findByActiveTrueOrderByNameAsc().stream()
                .map(householdService::toWardSummary)
                .toList();
    }

    @GetMapping("/config")
    @Operation(summary = "Get public operational configuration (token conversion ratio, min redeem tokens, time slots)")
    public PublicConfigResponse getConfig() {
        return new PublicConfigResponse(
                configService.getTokensPerRupee(),
                configService.getMinRedeemTokens(),
                configService.getDefaultVoucherValidityDays(),
                configService.getDefaultVoucherTokens(),
                configService.getAvailableTimeSlots()
        );
    }
}
