package com.pachapp.household.controller;

import com.pachapp.household.dto.PortalDtos.*;
import com.pachapp.household.service.PortalService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/portal")
@Tag(name = "Admin Portal", description = "Web portal APIs for IT Professionals, District Admins, and State Super Admin")
public class PortalController {

    private final PortalService portalService;

    public PortalController(PortalService portalService) {
        this.portalService = portalService;
    }

    // ---- Auth ----
    @PostMapping("/auth/login")
    @Operation(summary = "Sign in to the PachApp Admin Portal with username and password")
    public PortalLoginResponse login(@Valid @RequestBody PortalLoginRequest request) {
        return portalService.login(request);
    }

    @GetMapping("/auth/me")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Fetch current authenticated portal user profile")
    public PortalUserDto me(Authentication auth) {
        return portalService.getCurrentUser((Long) auth.getPrincipal());
    }

    // ---- IT Professional ----
    @GetMapping("/it/overview")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Overview KPIs for IT Professional dashboard")
    public ItOverviewDto itOverview(Authentication auth) {
        return portalService.getItOverview((Long) auth.getPrincipal());
    }

    @GetMapping("/it/households")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List households in scope for approval and QR activation")
    public List<PortalHouseholdItemDto> listHouseholds(Authentication auth) {
        return portalService.listHouseholds((Long) auth.getPrincipal());
    }

    @PostMapping("/it/households/{id}/approve")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Approve household registration and activate its House QR code")
    public PortalHouseholdItemDto approveHousehold(Authentication auth, @PathVariable Long id) {
        return portalService.approveHousehold((Long) auth.getPrincipal(), id);
    }

    @GetMapping("/it/verification-queue")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List pickup records pending verification")
    public List<VerificationQueueItemDto> verificationQueue(Authentication auth) {
        return portalService.listVerificationQueue((Long) auth.getPrincipal());
    }

    @PostMapping("/it/pickups/{id}/review")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Approve (credits tokens atomically) or reject a pickup record")
    public VerificationQueueItemDto reviewPickup(Authentication auth,
                                                 @PathVariable Long id,
                                                 @Valid @RequestBody PortalReviewPickupRequest request) {
        return portalService.reviewPickup((Long) auth.getPrincipal(), id, request);
    }

    @GetMapping("/it/workers")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List Green Army workers and leaderboard metrics")
    public List<WorkerLeaderboardItemDto> listWorkers(Authentication auth) {
        return portalService.listWorkers((Long) auth.getPrincipal());
    }

    @PostMapping("/it/workers")
    @ResponseStatus(HttpStatus.CREATED)
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Onboard a new Green Army worker")
    public WorkerLeaderboardItemDto createWorker(Authentication auth,
                                                 @Valid @RequestBody CreatePortalWorkerRequest request) {
        return portalService.createWorker((Long) auth.getPrincipal(), request);
    }

    @GetMapping("/it/tasks")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List published worker tasks and routes")
    public List<WorkerTaskDto> listTasks(Authentication auth) {
        return portalService.listTasks((Long) auth.getPrincipal());
    }

    @PostMapping("/it/tasks")
    @ResponseStatus(HttpStatus.CREATED)
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Publish a new route/target task to a worker")
    public WorkerTaskDto createTask(Authentication auth,
                                    @Valid @RequestBody CreateWorkerTaskRequest request) {
        return portalService.createTask((Long) auth.getPrincipal(), request);
    }

    @GetMapping("/it/plastic-warnings")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List households exceeding the 3-month plastic limit")
    public List<PlasticWarningItemDto> listPlasticWarnings(Authentication auth) {
        return portalService.listPlasticWarnings((Long) auth.getPrincipal());
    }

    @PostMapping("/it/plastic-warnings/{householdId}/notify")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Send a bilingual high-plastic usage warning notification to a household")
    public PlasticWarningItemDto sendPlasticWarning(Authentication auth, @PathVariable Long householdId) {
        return portalService.sendPlasticWarning((Long) auth.getPrincipal(), householdId);
    }

    @GetMapping("/it/issues")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List household support tickets and direct escalations")
    public List<PortalIssueItemDto> listIssues(Authentication auth) {
        return portalService.listIssues((Long) auth.getPrincipal());
    }

    @PostMapping("/it/issues/{ticketId}/escalate")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Escalate a household support ticket to the District Admin")
    public EscalationDto escalateTicket(Authentication auth, @PathVariable Long ticketId) {
        return portalService.escalateSupportTicket((Long) auth.getPrincipal(), ticketId);
    }

    @PostMapping("/it/escalations")
    @ResponseStatus(HttpStatus.CREATED)
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Raise a direct escalation to the District Admin")
    public EscalationDto createDirectEscalation(Authentication auth,
                                                @Valid @RequestBody CreateEscalationRequest request) {
        return portalService.createDirectEscalation((Long) auth.getPrincipal(), request);
    }

    // ---- District Admin ----
    @GetMapping("/district/overview")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Overview KPIs for District Admin dashboard")
    public DistrictOverviewDto districtOverview(Authentication auth) {
        return portalService.getDistrictOverview((Long) auth.getPrincipal());
    }

    @GetMapping("/district/local-bodies")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List local bodies and IT officers in the district")
    public List<LocalBodyDto> listLocalBodies(Authentication auth) {
        return portalService.listLocalBodies((Long) auth.getPrincipal());
    }

    @PostMapping("/district/local-bodies")
    @ResponseStatus(HttpStatus.CREATED)
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Create a local body and provision its IT Professional login account")
    public LocalBodyDto createLocalBody(Authentication auth,
                                        @Valid @RequestBody CreateLocalBodyRequest request) {
        return portalService.createLocalBody((Long) auth.getPrincipal(), request);
    }

    @GetMapping("/district/escalations")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List escalations received from local bodies in the district")
    public List<EscalationDto> districtEscalations(Authentication auth) {
        return portalService.listDistrictEscalations((Long) auth.getPrincipal());
    }

    @PostMapping("/district/escalations/{id}/resolve")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Resolve a district escalation")
    public EscalationDto resolveDistrictEscalation(Authentication auth,
                                                   @PathVariable Long id,
                                                   @RequestBody(required = false) ResolveEscalationRequest request) {
        return portalService.resolveEscalation((Long) auth.getPrincipal(), id, request);
    }

    // ---- Super Admin ----
    @GetMapping("/super/overview")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Statewide overview KPIs for Super Admin")
    public SuperOverviewDto superOverview(Authentication auth) {
        return portalService.getSuperOverview((Long) auth.getPrincipal());
    }

    @GetMapping("/super/admins")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List assigned District Admin accounts")
    public List<DistrictAdminDto> listDistrictAdmins(Authentication auth) {
        return portalService.listDistrictAdmins((Long) auth.getPrincipal());
    }

    @PostMapping("/super/admins")
    @ResponseStatus(HttpStatus.CREATED)
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Create and assign a District Admin login account")
    public DistrictAdminDto createDistrictAdmin(Authentication auth,
                                                @Valid @RequestBody CreateDistrictAdminRequest request) {
        return portalService.createDistrictAdmin((Long) auth.getPrincipal(), request);
    }

    @GetMapping("/super/escalations")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "List all escalations statewide")
    public List<EscalationDto> superEscalations(Authentication auth) {
        return portalService.listSuperEscalations((Long) auth.getPrincipal());
    }

    @PostMapping("/super/escalations/{id}/resolve")
    @SecurityRequirement(name = "BearerAuth")
    @Operation(summary = "Resolve an escalation from the Super Admin desk")
    public EscalationDto resolveSuperEscalation(Authentication auth,
                                                @PathVariable Long id,
                                                @RequestBody(required = false) ResolveEscalationRequest request) {
        return portalService.resolveEscalation((Long) auth.getPrincipal(), id, request);
    }
}
