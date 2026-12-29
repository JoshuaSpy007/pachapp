package com.pachapp.household.service;

import com.pachapp.household.dto.IntegrationDtos.ReviewPickupRequest;
import com.pachapp.household.dto.PortalDtos.*;
import com.pachapp.household.entity.*;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.*;
import com.pachapp.household.security.JwtService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class PortalService {

    private final UserRepository userRepo;
    private final PortalProfileRepository profileRepo;
    private final LocalBodyRepository localBodyRepo;
    private final HouseholdRepository householdRepo;
    private final PickupRecordRepository pickupRepo;
    private final WorkerRepository workerRepo;
    private final WorkerTaskRepository taskRepo;
    private final WardRepository wardRepo;
    private final SupportTicketRepository ticketRepo;
    private final EscalationRepository escalationRepo;
    private final NotificationRepository notificationRepo;
    private final IntegrationService integrationService;
    private final HouseholdService householdService;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public PortalService(UserRepository userRepo,
                         PortalProfileRepository profileRepo,
                         LocalBodyRepository localBodyRepo,
                         HouseholdRepository householdRepo,
                         PickupRecordRepository pickupRepo,
                         WorkerRepository workerRepo,
                         WorkerTaskRepository taskRepo,
                         WardRepository wardRepo,
                         SupportTicketRepository ticketRepo,
                         EscalationRepository escalationRepo,
                         NotificationRepository notificationRepo,
                         IntegrationService integrationService,
                         HouseholdService householdService,
                         PasswordEncoder passwordEncoder,
                         JwtService jwtService) {
        this.userRepo = userRepo;
        this.profileRepo = profileRepo;
        this.localBodyRepo = localBodyRepo;
        this.householdRepo = householdRepo;
        this.pickupRepo = pickupRepo;
        this.workerRepo = workerRepo;
        this.taskRepo = taskRepo;
        this.wardRepo = wardRepo;
        this.ticketRepo = ticketRepo;
        this.escalationRepo = escalationRepo;
        this.notificationRepo = notificationRepo;
        this.integrationService = integrationService;
        this.householdService = householdService;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    // =========================================================================
    // Authentication
    // =========================================================================

    @Transactional(readOnly = true)
    public PortalLoginResponse login(PortalLoginRequest req) {
        String cleanUsername = req.username().trim().toLowerCase();
        PortalProfile profile = profileRepo.findByUsernameIgnoreCase(cleanUsername)
                .orElseThrow(() -> ApiException.unauthorized("Invalid username or password."));

        User user = profile.getUser();
        if (!user.isActive() || !passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw ApiException.unauthorized("Invalid username or password.");
        }

        String token = jwtService.generateToken(user.getId(), profile.getUsername(), profile.getPortalRole());
        return new PortalLoginResponse(token, toPortalUserDto(profile));
    }

    @Transactional(readOnly = true)
    public PortalUserDto getCurrentUser(Long userId) {
        PortalProfile profile = requireProfile(userId);
        return toPortalUserDto(profile);
    }

    // =========================================================================
    // IT Professional (Local Body Scope)
    // =========================================================================

    @Transactional(readOnly = true)
    public ItOverviewDto getItOverview(Long userId) {
        PortalProfile profile = requireProfile(userId);
        LocalDate today = LocalDate.now();
        LocalDate yesterday = today.minusDays(1);

        List<Household> households = scopedHouseholds(profile);
        Set<Long> householdIds = households.stream().map(Household::getId).collect(Collectors.toSet());

        List<PickupRecord> scopedPickups = pickupRepo.findAllByOrderByCreatedAtDesc().stream()
                .filter(p -> householdIds.contains(p.getHousehold().getId()))
                .toList();

        long todayPickups = scopedPickups.stream()
                .filter(p -> today.equals(p.getPickupDate()))
                .count();

        BigDecimal yesterdayKg = scopedPickups.stream()
                .filter(p -> yesterday.equals(p.getPickupDate()) && p.getStatus() == PickupStatus.APPROVED)
                .map(p -> p.getPlasticWeightKg() != null ? p.getPlasticWeightKg() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        long pendingApprovals = households.stream().filter(h -> !h.isVerified()).count();
        long flagCount = scopedPickups.stream().filter(p -> p.getStatus() == PickupStatus.PENDING_REVIEW).count();
        long warningCount = buildPlasticWarnings(households).size();

        List<WorkerLeaderboardItemDto> leaderboard = listWorkers(userId);
        WorkerLeaderboardItemDto topWorker = leaderboard.stream()
                .max(Comparator.comparing(WorkerLeaderboardItemDto::kg))
                .filter(w -> w.kg().compareTo(BigDecimal.ZERO) > 0)
                .orElse(leaderboard.isEmpty() ? null : leaderboard.get(0));

        return new ItOverviewDto(todayPickups, yesterdayKg, pendingApprovals, flagCount, warningCount, topWorker);
    }

    @Transactional(readOnly = true)
    public List<PortalHouseholdItemDto> listHouseholds(Long userId) {
        PortalProfile profile = requireProfile(userId);
        return scopedHouseholds(profile).stream()
                .map(h -> new PortalHouseholdItemDto(
                        h.getId(),
                        "H-" + h.getId(),
                        h.getUser().getFullName(),
                        h.getWard() != null ? h.getWard().getName() : "-",
                        h.getLocality(),
                        h.getUser().getPhone(),
                        h.getUser().getEmail(),
                        h.isVerified() ? "APPROVED" : "PENDING",
                        h.isVerified() ? h.getHouseQrCode() : null,
                        h.isMonthlyFeePaid(),
                        h.getCreatedAt()
                ))
                .toList();
    }

    @Transactional
    public PortalHouseholdItemDto approveHousehold(Long userId, Long householdId) {
        requireProfile(userId);
        Household h = householdRepo.findById(householdId)
                .orElseThrow(() -> ApiException.notFound("Household not found."));
        h.setVerified(true);
        h.setUpdatedAt(Instant.now());
        h = householdRepo.save(h);

        householdService.createNotification(h,
                "Household Approved!",
                "വീട് അംഗീകരിച്ചു!",
                "Your household account has been verified. Your House QR code (" + h.getHouseQrCode() + ") is now active.",
                "നിങ്ങളുടെ വീട് അക്കൗണ്ട് അംഗീകരിച്ചു. QR കോഡ് (" + h.getHouseQrCode() + ") ഇപ്പോൾ സജീവമാണ്.",
                NotificationType.SYSTEM);

        return new PortalHouseholdItemDto(
                h.getId(),
                "H-" + h.getId(),
                h.getUser().getFullName(),
                h.getWard() != null ? h.getWard().getName() : "-",
                h.getLocality(),
                h.getUser().getPhone(),
                h.getUser().getEmail(),
                "APPROVED",
                h.getHouseQrCode(),
                h.isMonthlyFeePaid(),
                h.getCreatedAt()
        );
    }

    @Transactional(readOnly = true)
    public List<VerificationQueueItemDto> listVerificationQueue(Long userId) {
        PortalProfile profile = requireProfile(userId);
        Set<Long> householdIds = scopedHouseholds(profile).stream()
                .map(Household::getId).collect(Collectors.toSet());

        return pickupRepo.findAllByOrderByCreatedAtDesc().stream()
                .filter(p -> householdIds.contains(p.getHousehold().getId()))
                .filter(p -> p.getStatus() == PickupStatus.PENDING_REVIEW)
                .map(this::toVerificationItem)
                .toList();
    }

    @Transactional
    public VerificationQueueItemDto reviewPickup(Long userId, Long pickupId, PortalReviewPickupRequest req) {
        PortalProfile profile = requireProfile(userId);
        integrationService.reviewPickup(pickupId, new ReviewPickupRequest(
                req.status(),
                req.tokensAwarded(),
                profile.getUsername(),
                req.reviewNote()
        ));
        PickupRecord updated = pickupRepo.findById(pickupId)
                .orElseThrow(() -> ApiException.notFound("Pickup record not found."));
        return toVerificationItem(updated);
    }

    @Transactional(readOnly = true)
    public List<WorkerLeaderboardItemDto> listWorkers(Long userId) {
        PortalProfile profile = requireProfile(userId);
        List<Worker> workers = scopedWorkers(profile);
        List<PickupRecord> allPickups = pickupRepo.findAllByOrderByCreatedAtDesc();

        return workers.stream().map(w -> {
            List<PickupRecord> wp = allPickups.stream()
                    .filter(p -> p.getWorker() != null && p.getWorker().getId().equals(w.getId()))
                    .toList();

            long approvedHouses = wp.stream()
                    .filter(p -> p.getStatus() == PickupStatus.APPROVED)
                    .map(p -> p.getHousehold().getId())
                    .distinct()
                    .count();

            BigDecimal approvedKg = wp.stream()
                    .filter(p -> p.getStatus() == PickupStatus.APPROVED)
                    .map(p -> p.getPlasticWeightKg() != null ? p.getPlasticWeightKg() : BigDecimal.ZERO)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            long edits = wp.stream()
                    .filter(p -> p.getVerificationSource() == VerificationSource.MANUAL_COUNT)
                    .count();

            long bonuses = approvedKg.compareTo(new BigDecimal("10")) >= 0
                    ? approvedKg.multiply(new BigDecimal("5")).longValue()
                    : 0L;

            boolean highEditRate = !wp.isEmpty() && edits >= 3 && (edits * 2 >= wp.size());

            return new WorkerLeaderboardItemDto(
                    w.getId(),
                    w.getWorkerCode(),
                    w.getDisplayName(),
                    w.getUser() != null ? w.getUser().getEmail() : null,
                    w.getPhone(),
                    w.getWard() != null ? w.getWard().getName() : "Unassigned",
                    w.getVehicleId(),
                    approvedHouses,
                    approvedKg,
                    bonuses,
                    edits,
                    highEditRate,
                    w.isActive()
            );
        }).sorted(Comparator.comparing(WorkerLeaderboardItemDto::kg).reversed()).toList();
    }

    @Transactional
    public WorkerLeaderboardItemDto createWorker(Long userId, CreatePortalWorkerRequest req) {
        PortalProfile profile = requireProfile(userId);
        String email = req.email().trim().toLowerCase();
        if (userRepo.existsByEmailIgnoreCase(email)) {
            throw ApiException.conflict("An account with this email already exists: " + email);
        }
        String phone = blankToNull(req.phone());
        if (phone != null && userRepo.existsByPhone(phone)) {
            throw ApiException.conflict("An account with this phone number already exists.");
        }

        User workerUser = new User();
        workerUser.setEmail(email);
        workerUser.setPhone(phone);
        workerUser.setFullName(req.name().trim());
        workerUser.setPasswordHash(passwordEncoder.encode(req.password().trim()));
        workerUser.setRole(Role.WORKER);
        workerUser.setPreferredLanguage("en");
        workerUser.setActive(true);
        workerUser.setEmailVerified(true);
        workerUser.setEmailVerifiedAt(Instant.now());
        workerUser.setCreatedAt(Instant.now());
        workerUser.setUpdatedAt(Instant.now());
        workerUser = userRepo.save(workerUser);

        Worker w = new Worker();
        w.setUser(workerUser);
        w.setWorkerCode("GA-" + (System.currentTimeMillis() % 100000));
        w.setDisplayName(req.name().trim());
        w.setPhone(phone);
        w.setVehicleId(blankToNull(req.vehicleId()));
        w.setActive(true);
        w.setCreatedAt(Instant.now());

        if (req.ward() != null && !req.ward().isBlank()) {
            Ward ward = findOrCreateWard(req.ward().trim(), profile);
            w.setWard(ward);
        }
        w = workerRepo.save(w);

        return new WorkerLeaderboardItemDto(
                w.getId(),
                w.getWorkerCode(),
                w.getDisplayName(),
                email,
                w.getPhone(),
                w.getWard() != null ? w.getWard().getName() : "Unassigned",
                w.getVehicleId(),
                0,
                BigDecimal.ZERO,
                0,
                0,
                false,
                true
        );
    }

    @Transactional(readOnly = true)
    public List<WorkerTaskDto> listTasks(Long userId) {
        PortalProfile profile = requireProfile(userId);
        List<WorkerTask> tasks = profile.getLocalBody() != null
                ? taskRepo.findByLocalBodyIdOrderByCreatedAtDesc(profile.getLocalBody().getId())
                : taskRepo.findAllByOrderByCreatedAtDesc();

        return tasks.stream().map(this::toTaskDto).toList();
    }

    @Transactional
    public WorkerTaskDto createTask(Long userId, CreateWorkerTaskRequest req) {
        PortalProfile profile = requireProfile(userId);
        Worker worker = workerRepo.findById(req.workerId())
                .orElseThrow(() -> ApiException.notFound("Worker not found."));

        WorkerTask task = new WorkerTask();
        task.setWorker(worker);
        task.setLocalBody(profile.getLocalBody());
        task.setWardName(req.ward().trim());
        task.setScheduleLabel(req.schedule().trim());
        task.setTargetText(req.target().trim());
        task.setCreatedByUser(profile.getUser());
        task.setCreatedAt(Instant.now());
        task = taskRepo.save(task);
        return toTaskDto(task);
    }

    @Transactional(readOnly = true)
    public List<PlasticWarningItemDto> listPlasticWarnings(Long userId) {
        PortalProfile profile = requireProfile(userId);
        return buildPlasticWarnings(scopedHouseholds(profile));
    }

    @Transactional
    public PlasticWarningItemDto sendPlasticWarning(Long userId, Long householdId) {
        requireProfile(userId);
        Household hh = householdRepo.findById(householdId)
                .orElseThrow(() -> ApiException.notFound("Household not found."));
        BigDecimal totalKg = compute3mPlasticKg(hh.getId());
        BigDecimal limitKg = hh.getWard() != null && hh.getWard().getPlasticLimit3mKg() != null
                ? hh.getWard().getPlasticLimit3mKg()
                : new BigDecimal("4.00");

        householdService.createNotification(hh,
                "High Plastic Usage Warning",
                "അമിത പ്ലാസ്റ്റിക് ഉപയോഗ മുന്നറിയിപ്പ്",
                "Your recorded plastic usage (" + totalKg + " kg) exceeds the limit of " + limitKg + " kg. Please reduce single-use plastic.",
                "നിങ്ങളുടെ പ്ലാസ്റ്റിക് ഉപയോഗം (" + totalKg + " kg) പരിധി (" + limitKg + " kg) കടന്നിരിക്കുന്നു.",
                NotificationType.PLASTIC_ALERT);

        return new PlasticWarningItemDto(
                hh.getId(),
                "H-" + hh.getId(),
                hh.getUser().getFullName(),
                hh.getWard() != null ? hh.getWard().getName() : "-",
                totalKg + " kg",
                limitKg + " kg",
                totalKg,
                limitKg,
                true
        );
    }

    @Transactional(readOnly = true)
    public List<PortalIssueItemDto> listIssues(Long userId) {
        PortalProfile profile = requireProfile(userId);
        Set<Long> householdIds = scopedHouseholds(profile).stream()
                .map(Household::getId).collect(Collectors.toSet());

        List<PortalIssueItemDto> items = new ArrayList<>();

        // Household support tickets
        for (SupportTicket t : ticketRepo.findAllByOrderByCreatedAtDesc()) {
            if (!householdIds.contains(t.getHousehold().getId())) continue;
            var esc = escalationRepo.findBySupportTicketId(t.getId());
            items.add(new PortalIssueItemDto(
                    "TKT-" + t.getId(),
                    t.getId(),
                    esc.map(Escalation::getCode).orElse(null),
                    t.getSubject() + ": " + t.getMessage(),
                    "Household (" + t.getHousehold().getUser().getFullName() + ")",
                    t.getStatus().name(),
                    esc.isPresent(),
                    t.getCreatedAt()
            ));
        }

        // Direct IT escalations (not tied to a support ticket)
        List<Escalation> escalations = profile.getLocalBody() != null
                ? escalationRepo.findByLocalBodyIdOrderByCreatedAtDesc(profile.getLocalBody().getId())
                : escalationRepo.findAllByOrderByCreatedAtDesc();

        for (Escalation e : escalations) {
            if (e.getSupportTicket() != null) continue;
            items.add(new PortalIssueItemDto(
                    e.getCode(),
                    null,
                    e.getCode(),
                    e.getSummary(),
                    e.getSourceLabel() != null ? e.getSourceLabel() : "IT Officer (" + e.getIssueType() + ")",
                    e.getStatus(),
                    true,
                    e.getCreatedAt()
            ));
        }

        items.sort(Comparator.comparing(PortalIssueItemDto::createdAt).reversed());
        return items;
    }

    @Transactional
    public EscalationDto escalateSupportTicket(Long userId, Long ticketId) {
        PortalProfile profile = requireProfile(userId);
        SupportTicket ticket = ticketRepo.findById(ticketId)
                .orElseThrow(() -> ApiException.notFound("Support ticket not found."));

        var existing = escalationRepo.findBySupportTicketId(ticketId);
        if (existing.isPresent()) {
            return toEscalationDto(existing.get());
        }

        Escalation e = new Escalation();
        e.setCode("ESC-" + System.currentTimeMillis() % 1000000);
        e.setDistrict(resolveDistrict(profile, ticket.getWard()));
        e.setLocalBody(profile.getLocalBody());
        e.setLocalBodyName(profile.getScopeLabel());
        e.setIssueType("Household Support Ticket");
        e.setSummary(ticket.getSubject() + ": " + ticket.getMessage());
        e.setSourceLabel("Household (" + ticket.getHousehold().getUser().getFullName() + ")");
        e.setSupportTicket(ticket);
        e.setStatus("OPEN");
        e.setCreatedByUser(profile.getUser());
        e.setCreatedAt(Instant.now());
        e.setUpdatedAt(Instant.now());
        return toEscalationDto(escalationRepo.save(e));
    }

    @Transactional
    public EscalationDto createDirectEscalation(Long userId, CreateEscalationRequest req) {
        PortalProfile profile = requireProfile(userId);
        Escalation e = new Escalation();
        e.setCode("ESC-" + System.currentTimeMillis() % 1000000);
        e.setDistrict(profile.getDistrict() != null ? profile.getDistrict() : "Wayanad");
        e.setLocalBody(profile.getLocalBody());
        e.setLocalBodyName(profile.getScopeLabel());
        e.setIssueType(req.type().trim());
        e.setSummary(req.summary().trim());
        e.setSourceLabel("IT Officer (" + req.type().trim() + ")");
        e.setStatus("OPEN");
        e.setCreatedByUser(profile.getUser());
        e.setCreatedAt(Instant.now());
        e.setUpdatedAt(Instant.now());
        return toEscalationDto(escalationRepo.save(e));
    }

    // =========================================================================
    // District Admin Scope
    // =========================================================================

    @Transactional(readOnly = true)
    public DistrictOverviewDto getDistrictOverview(Long userId) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.DISTRICT_ADMIN, Role.SUPER_ADMIN, Role.ADMIN);
        String district = profile.getDistrict();

        List<LocalBody> lbs = district != null
                ? localBodyRepo.findByDistrictIgnoreCaseOrderByCreatedAtDesc(district)
                : localBodyRepo.findAllByOrderByCreatedAtDesc();

        long activeOfficers = lbs.stream().filter(lb -> lb.getOfficerUser() != null).count();
        long openEscalations = district != null
                ? escalationRepo.countByDistrictIgnoreCaseAndStatusNot(district, "RESOLVED")
                : escalationRepo.countByStatusNot("RESOLVED");

        BigDecimal totalKg = pickupRepo.findAllByOrderByCreatedAtDesc().stream()
                .filter(p -> p.getStatus() == PickupStatus.APPROVED)
                .filter(p -> district == null || (p.getHousehold().getWard() != null
                        && district.equalsIgnoreCase(p.getHousehold().getWard().getDistrict())))
                .map(p -> p.getPlasticWeightKg() != null ? p.getPlasticWeightKg() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return new DistrictOverviewDto(lbs.size(), activeOfficers, openEscalations, totalKg);
    }

    @Transactional(readOnly = true)
    public List<LocalBodyDto> listLocalBodies(Long userId) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.DISTRICT_ADMIN, Role.SUPER_ADMIN, Role.ADMIN);
        String district = profile.getDistrict();

        List<LocalBody> lbs = district != null
                ? localBodyRepo.findByDistrictIgnoreCaseOrderByCreatedAtDesc(district)
                : localBodyRepo.findAllByOrderByCreatedAtDesc();

        return lbs.stream().map(this::toLocalBodyDto).toList();
    }

    @Transactional
    public LocalBodyDto createLocalBody(Long userId, CreateLocalBodyRequest req) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.DISTRICT_ADMIN, Role.SUPER_ADMIN, Role.ADMIN);
        String district = profile.getDistrict() != null ? profile.getDistrict() : "Wayanad";

        String cleanCode = (req.code() != null && !req.code().isBlank()
                ? req.code().trim()
                : req.name().trim())
                .toLowerCase()
                .replaceAll("[^a-z0-9]+", "_")
                .replaceAll("^_|_$", "");

        if (localBodyRepo.findByCodeIgnoreCase(cleanCode).isPresent()) {
            throw ApiException.conflict("Local body code already exists: " + cleanCode);
        }

        String officerUsername = req.officerUsername().trim().toLowerCase();
        if (profileRepo.existsByUsernameIgnoreCase(officerUsername)) {
            throw ApiException.conflict("Username is already in use: " + officerUsername);
        }

        String rawPassword = (req.officerPassword() != null && !req.officerPassword().isBlank())
                ? req.officerPassword().trim()
                : "Pachapp@123";

        User officer = new User();
        officer.setEmail(officerUsername + "@portal.pachapp.local");
        officer.setFullName(req.officerName() != null && !req.officerName().isBlank()
                ? req.officerName().trim()
                : req.name().trim() + " IT Officer");
        officer.setPasswordHash(passwordEncoder.encode(rawPassword));
        officer.setRole(Role.IT_PRO);
        officer.setPreferredLanguage("en");
        officer.setActive(true);
        officer.setEmailVerified(true);
        officer.setEmailVerifiedAt(Instant.now());
        officer.setCreatedAt(Instant.now());
        officer.setUpdatedAt(Instant.now());
        officer = userRepo.save(officer);

        LocalBody lb = new LocalBody();
        lb.setCode(cleanCode);
        lb.setName(req.name().trim());
        lb.setType(req.type().trim().toUpperCase());
        lb.setDistrict(district);
        lb.setOfficerUser(officer);
        lb.setStatus("ACTIVE");
        lb.setCreatedAt(Instant.now());
        lb.setUpdatedAt(Instant.now());
        lb = localBodyRepo.save(lb);

        PortalProfile officerProfile = new PortalProfile();
        officerProfile.setUser(officer);
        officerProfile.setUsername(officerUsername);
        officerProfile.setPortalRole(Role.IT_PRO);
        officerProfile.setScopeLabel(lb.getName());
        officerProfile.setDistrict(district);
        officerProfile.setLocalBody(lb);
        officerProfile.setStatus("ACTIVE");
        officerProfile.setCreatedAt(Instant.now());
        officerProfile.setUpdatedAt(Instant.now());
        profileRepo.save(officerProfile);

        return toLocalBodyDto(lb);
    }

    @Transactional(readOnly = true)
    public List<EscalationDto> listDistrictEscalations(Long userId) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.DISTRICT_ADMIN, Role.SUPER_ADMIN, Role.ADMIN);
        String district = profile.getDistrict();

        List<Escalation> list = district != null
                ? escalationRepo.findByDistrictIgnoreCaseOrderByCreatedAtDesc(district)
                : escalationRepo.findAllByOrderByCreatedAtDesc();

        return list.stream().map(this::toEscalationDto).toList();
    }

    @Transactional
    public EscalationDto resolveEscalation(Long userId, Long escalationId, ResolveEscalationRequest req) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.DISTRICT_ADMIN, Role.SUPER_ADMIN, Role.ADMIN);

        Escalation e = escalationRepo.findById(escalationId)
                .orElseThrow(() -> ApiException.notFound("Escalation not found."));
        if (profile.getPortalRole() == Role.DISTRICT_ADMIN
                && profile.getDistrict() != null
                && !profile.getDistrict().equalsIgnoreCase(e.getDistrict())) {
            throw ApiException.forbidden("You can only resolve escalations in your district.");
        }

        e.setStatus("RESOLVED");
        e.setResolutionNote(req != null ? blankToNull(req.resolutionNote()) : null);
        e.setResolvedByUser(profile.getUser());
        e.setResolvedAt(Instant.now());
        e.setUpdatedAt(Instant.now());
        e = escalationRepo.save(e);

        if (e.getSupportTicket() != null) {
            SupportTicket ticket = e.getSupportTicket();
            ticket.setStatus(SupportTicketStatus.RESOLVED);
            ticket.setResolutionNote(e.getResolutionNote() != null ? e.getResolutionNote() : "Resolved by " + profile.getUser().getFullName());
            ticket.setUpdatedAt(Instant.now());
            ticketRepo.save(ticket);
        }

        return toEscalationDto(e);
    }

    // =========================================================================
    // Super Admin Scope (Statewide)
    // =========================================================================

    @Transactional(readOnly = true)
    public SuperOverviewDto getSuperOverview(Long userId) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.SUPER_ADMIN, Role.ADMIN);

        long districtAdminsCount = profileRepo.countByPortalRole(Role.DISTRICT_ADMIN);
        long openEscalationsCount = escalationRepo.countByStatusNot("RESOLVED");
        BigDecimal totalStatePlasticKg = pickupRepo.findAllByOrderByCreatedAtDesc().stream()
                .filter(p -> p.getStatus() == PickupStatus.APPROVED)
                .map(p -> p.getPlasticWeightKg() != null ? p.getPlasticWeightKg() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        return new SuperOverviewDto(14, districtAdminsCount, openEscalationsCount, totalStatePlasticKg);
    }

    @Transactional(readOnly = true)
    public List<DistrictAdminDto> listDistrictAdmins(Long userId) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.SUPER_ADMIN, Role.ADMIN);

        return profileRepo.findByPortalRoleOrderByCreatedAtDesc(Role.DISTRICT_ADMIN).stream()
                .map(p -> new DistrictAdminDto(
                        p.getId(),
                        "DA-" + p.getId(),
                        p.getDistrict(),
                        p.getUser().getFullName(),
                        p.getUsername(),
                        p.getStatus()
                ))
                .toList();
    }

    @Transactional
    public DistrictAdminDto createDistrictAdmin(Long userId, CreateDistrictAdminRequest req) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.SUPER_ADMIN, Role.ADMIN);

        String username = req.username().trim().toLowerCase();
        if (profileRepo.existsByUsernameIgnoreCase(username)) {
            throw ApiException.conflict("Username already exists: " + username);
        }

        String rawPassword = (req.password() != null && !req.password().isBlank())
                ? req.password().trim()
                : "Kerala@2026";

        User user = new User();
        user.setEmail(username + "@portal.pachapp.local");
        user.setFullName(req.name().trim());
        user.setPasswordHash(passwordEncoder.encode(rawPassword));
        user.setRole(Role.DISTRICT_ADMIN);
        user.setPreferredLanguage("en");
        user.setActive(true);
        user.setEmailVerified(true);
        user.setEmailVerifiedAt(Instant.now());
        user.setCreatedAt(Instant.now());
        user.setUpdatedAt(Instant.now());
        user = userRepo.save(user);

        PortalProfile newProfile = new PortalProfile();
        newProfile.setUser(user);
        newProfile.setUsername(username);
        newProfile.setPortalRole(Role.DISTRICT_ADMIN);
        newProfile.setScopeLabel(req.district().trim());
        newProfile.setDistrict(req.district().trim());
        newProfile.setStatus("ACTIVE");
        newProfile.setCreatedAt(Instant.now());
        newProfile.setUpdatedAt(Instant.now());
        newProfile = profileRepo.save(newProfile);

        return new DistrictAdminDto(
                newProfile.getId(),
                "DA-" + newProfile.getId(),
                newProfile.getDistrict(),
                user.getFullName(),
                newProfile.getUsername(),
                newProfile.getStatus()
        );
    }

    @Transactional(readOnly = true)
    public List<EscalationDto> listSuperEscalations(Long userId) {
        PortalProfile profile = requireProfile(userId);
        requireRole(profile, Role.SUPER_ADMIN, Role.ADMIN);
        return escalationRepo.findAllByOrderByCreatedAtDesc().stream()
                .map(this::toEscalationDto)
                .toList();
    }

    // =========================================================================
    // Helpers
    // =========================================================================

    private PortalProfile requireProfile(Long userId) {
        return profileRepo.findByUserId(userId)
                .orElseThrow(() -> ApiException.forbidden("Portal profile not found for this account."));
    }

    private void requireRole(PortalProfile profile, Role... allowed) {
        for (Role r : allowed) {
            if (profile.getPortalRole() == r) return;
        }
        throw ApiException.forbidden("You do not have permission to perform this action.");
    }

    private List<Household> scopedHouseholds(PortalProfile profile) {
        List<Household> all = householdRepo.findAllByOrderByCreatedAtDesc();
        if (profile.getLocalBody() == null) return all;

        String lbName = profile.getLocalBody().getName();
        String district = profile.getDistrict();

        List<Household> matched = all.stream()
                .filter(h -> h.getWard() != null && (
                        lbName.equalsIgnoreCase(h.getWard().getLocalBodyName())
                                || (district != null && district.equalsIgnoreCase(h.getWard().getDistrict()))
                ))
                .toList();

        // Fallback: if households exist in other wards during early testing/single-ward setup, show all
        return matched.isEmpty() ? all : matched;
    }

    private List<Worker> scopedWorkers(PortalProfile profile) {
        List<Worker> all = workerRepo.findAllByOrderByDisplayNameAsc();
        if (profile.getLocalBody() == null) return all;

        String lbName = profile.getLocalBody().getName();
        String district = profile.getDistrict();
        List<Worker> matched = all.stream()
                .filter(w -> w.getWard() == null
                        || lbName.equalsIgnoreCase(w.getWard().getLocalBodyName())
                        || (district != null && district.equalsIgnoreCase(w.getWard().getDistrict())))
                .toList();
        return matched.isEmpty() ? all : matched;
    }

    private List<PlasticWarningItemDto> buildPlasticWarnings(List<Household> households) {
        List<PlasticWarningItemDto> result = new ArrayList<>();
        for (Household hh : households) {
            BigDecimal totalKg = compute3mPlasticKg(hh.getId());
            BigDecimal limitKg = hh.getWard() != null && hh.getWard().getPlasticLimit3mKg() != null
                    ? hh.getWard().getPlasticLimit3mKg()
                    : new BigDecimal("4.00");
            if (totalKg.compareTo(limitKg) > 0) {
                boolean notified = notificationRepo.findByHouseholdIdOrderByCreatedAtDesc(hh.getId()).stream()
                        .anyMatch(n -> n.getNotifType() == NotificationType.PLASTIC_ALERT);
                result.add(new PlasticWarningItemDto(
                        hh.getId(),
                        "H-" + hh.getId(),
                        hh.getUser().getFullName(),
                        hh.getWard() != null ? hh.getWard().getName() : "-",
                        totalKg + " kg",
                        limitKg + " kg",
                        totalKg,
                        limitKg,
                        notified
                ));
            }
        }
        return result;
    }

    private BigDecimal compute3mPlasticKg(Long householdId) {
        LocalDate end = LocalDate.now();
        LocalDate start = end.minusMonths(3);
        return pickupRepo.findByHouseholdIdAndPickupDateBetweenAndStatusNot(
                        householdId, start, end, PickupStatus.REJECTED)
                .stream()
                .map(p -> p.getPlasticWeightKg() != null ? p.getPlasticWeightKg() : BigDecimal.ZERO)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    private Ward findOrCreateWard(String wardName, PortalProfile profile) {
        String code = wardName.toUpperCase().replaceAll("[^A-Z0-9]+", "_").replaceAll("^_|_$", "");
        return wardRepo.findByCodeIgnoreCase(code).orElseGet(() -> {
            Ward w = new Ward();
            w.setCode(code);
            w.setName(wardName);
            w.setLocalBodyName(profile.getScopeLabel());
            w.setDistrict(profile.getDistrict() != null ? profile.getDistrict() : "Wayanad");
            w.setActive(true);
            w.setCreatedAt(Instant.now());
            w.setUpdatedAt(Instant.now());
            return wardRepo.save(w);
        });
    }

    private String resolveDistrict(PortalProfile profile, Ward ward) {
        if (profile.getDistrict() != null && !profile.getDistrict().isBlank()) return profile.getDistrict();
        if (ward != null && ward.getDistrict() != null && !ward.getDistrict().isBlank()) return ward.getDistrict();
        return "Wayanad";
    }

    private PortalUserDto toPortalUserDto(PortalProfile profile) {
        LocalBody lb = profile.getLocalBody();
        return new PortalUserDto(
                profile.getUser().getId(),
                profile.getUsername(),
                profile.getUser().getFullName(),
                profile.getPortalRole().name(),
                profile.getScopeLabel(),
                profile.getDistrict(),
                lb != null ? lb.getId() : null,
                lb != null ? lb.getCode() : null,
                lb != null ? lb.getName() : null
        );
    }

    private VerificationQueueItemDto toVerificationItem(PickupRecord r) {
        String reason = r.getVerificationSource() == VerificationSource.MANUAL_COUNT
                ? "MANUAL_ENTRY"
                : "AI_REVIEW";
        String kg = (r.getPlasticWeightKg() != null ? r.getPlasticWeightKg() : BigDecimal.ZERO) + " kg";
        return new VerificationQueueItemDto(
                r.getId(),
                "PKP-" + r.getId(),
                "H-" + r.getHousehold().getId(),
                r.getHousehold().getUser().getFullName(),
                reason,
                r.getWorker() != null ? r.getWorker().getDisplayName() : "Unassigned",
                r.getVerificationSource() == VerificationSource.AI_VISION ? kg : "-",
                kg,
                r.getSummaryText(),
                r.getStatus().name(),
                r.getPickupDate(),
                r.getTokensAwarded(),
                r.getPhotoUrl()
        );
    }

    private WorkerTaskDto toTaskDto(WorkerTask t) {
        return new WorkerTaskDto(
                t.getId(),
                "TSK-" + t.getId(),
                t.getWorker().getId(),
                t.getWorker().getDisplayName(),
                t.getWardName(),
                t.getScheduleLabel(),
                t.getTargetText(),
                t.getCreatedAt()
        );
    }

    private EscalationDto toEscalationDto(Escalation e) {
        return new EscalationDto(
                e.getId(),
                e.getCode(),
                e.getDistrict(),
                e.getLocalBodyName(),
                e.getIssueType(),
                e.getSummary(),
                e.getSourceLabel(),
                e.getStatus(),
                e.getResolutionNote(),
                e.getCreatedAt(),
                e.getResolvedAt()
        );
    }

    private LocalBodyDto toLocalBodyDto(LocalBody lb) {
        String officerName = "Unassigned";
        String officerUsername = "";
        if (lb.getOfficerUser() != null) {
            officerName = lb.getOfficerUser().getFullName();
            officerUsername = profileRepo.findByUserId(lb.getOfficerUser().getId())
                    .map(PortalProfile::getUsername)
                    .orElse("");
        }
        return new LocalBodyDto(
                lb.getId(),
                lb.getCode(),
                lb.getName(),
                lb.getType(),
                lb.getDistrict(),
                officerName,
                officerUsername,
                lb.getStatus()
        );
    }

    private String blankToNull(String value) {
        return (value == null || value.isBlank()) ? null : value.trim();
    }
}
