package com.pachapp.household.service;

import com.pachapp.household.dto.WorkerDtos.*;
import com.pachapp.household.entity.*;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;

@Service
public class WorkerService {

    private final WorkerRepository workerRepo;
    private final UserRepository userRepo;
    private final HouseholdRepository householdRepo;
    private final PickupRecordRepository pickupRepo;
    private final WorkerTaskRepository taskRepo;
    private final WorkerMessageRepository messageRepo;
    private final HouseholdService householdService;
    private final AppConfigService configService;

    public WorkerService(WorkerRepository workerRepo,
                         UserRepository userRepo,
                         HouseholdRepository householdRepo,
                         PickupRecordRepository pickupRepo,
                         WorkerTaskRepository taskRepo,
                         WorkerMessageRepository messageRepo,
                         HouseholdService householdService,
                         AppConfigService configService) {
        this.workerRepo = workerRepo;
        this.userRepo = userRepo;
        this.householdRepo = householdRepo;
        this.pickupRepo = pickupRepo;
        this.taskRepo = taskRepo;
        this.messageRepo = messageRepo;
        this.householdService = householdService;
        this.configService = configService;
    }

    @Transactional(readOnly = true)
    public WorkerDashboardDto getDashboard(Long userId) {
        Worker worker = requireWorker(userId);
        List<PickupRecord> pickups = pickupRepo.findByWorkerIdOrderByPickupDateDescCreatedAtDesc(worker.getId());
        List<WorkerTask> tasks = taskRepo.findByWorkerIdOrderByCreatedAtDesc(worker.getId());
        int tokensPerRupee = configService.getInt("tokens_per_rupee", 10);

        LocalDate monthStart = LocalDate.now().withDayOfMonth(1);
        long housesThisMonth = pickups.stream()
                .filter(p -> !p.getPickupDate().isBefore(monthStart) && p.getStatus() != PickupStatus.REJECTED)
                .map(p -> p.getHousehold().getId())
                .distinct()
                .count();

        long bonusTokens = pickups.stream()
                .filter(p -> p.getStatus() != PickupStatus.REJECTED)
                .mapToLong(PickupRecord::getWorkerBonusTokens)
                .sum();

        List<Household> wardHouseholds = scopedHouseholds(worker);
        long available = wardHouseholds.size();
        long todayCount = !tasks.isEmpty() ? Math.max(available, 1) : available;
        String timeSlot = !tasks.isEmpty() ? tasks.get(0).getScheduleLabel() : "9:00 AM - 1:00 PM";
        String locality = worker.getWard() != null ? worker.getWard().getName() : "Assigned Ward";
        String localBody = worker.getWard() != null ? worker.getWard().getLocalBodyName() : "PachApp Local Body";

        long unread = messageRepo.countByWorkerIdAndReadFalse(worker.getId());

        return new WorkerDashboardDto(
                worker.getId(),
                worker.getWorkerCode(),
                worker.getDisplayName(),
                worker.getUser() != null ? worker.getUser().getEmail() : null,
                locality,
                localBody,
                worker.getUser() != null ? worker.getUser().getPreferredLanguage() : "en",
                locality,
                todayCount,
                timeSlot,
                available,
                0L,
                housesThisMonth,
                250L,
                bonusTokens,
                tokensToInr(bonusTokens, tokensPerRupee),
                unread
        );
    }

    @Transactional(readOnly = true)
    public WorkerBonusSummaryDto getBonuses(Long userId) {
        Worker worker = requireWorker(userId);
        List<PickupRecord> pickups = pickupRepo.findByWorkerIdOrderByPickupDateDescCreatedAtDesc(worker.getId());
        int tokensPerRupee = configService.getInt("tokens_per_rupee", 10);

        long verified = pickups.stream()
                .filter(p -> p.getStatus() == PickupStatus.APPROVED)
                .mapToLong(PickupRecord::getWorkerBonusTokens)
                .sum();

        long pending = pickups.stream()
                .filter(p -> p.getStatus() == PickupStatus.PENDING_REVIEW)
                .mapToLong(PickupRecord::getWorkerBonusTokens)
                .sum();

        long total = verified + pending;
        String periodLabel = LocalDate.now().format(DateTimeFormatter.ofPattern("MMMM yyyy", Locale.ENGLISH)) + " Incentive";
        String localBody = worker.getWard() != null ? worker.getWard().getLocalBodyName() : "Local Body";

        List<WorkerEarningItemDto> recent = pickups.stream()
                .limit(20)
                .map(p -> new WorkerEarningItemDto(
                        p.getId(),
                        "House " + p.getHousehold().getHouseNumber() + " • " + p.getHousehold().getLocality(),
                        p.getPickupDate(),
                        p.getStatus().name(),
                        p.getVerificationSource().name(),
                        p.getWorkerBonusTokens()
                ))
                .toList();

        return new WorkerBonusSummaryDto(
                periodLabel,
                total,
                tokensToInr(total, tokensPerRupee),
                tokensPerRupee,
                verified,
                pending,
                localBody,
                recent
        );
    }

    @Transactional(readOnly = true)
    public List<WorkerHistoryItemDto> getHistory(Long userId, String filter) {
        Worker worker = requireWorker(userId);
        String f = filter == null ? "ALL" : filter.trim().toUpperCase();

        return pickupRepo.findByWorkerIdOrderByPickupDateDescCreatedAtDesc(worker.getId()).stream()
                .filter(p -> {
                    if ("VERIFIED".equals(f)) return p.getStatus() == PickupStatus.APPROVED;
                    if ("FLAGGED".equals(f)) return p.getStatus() == PickupStatus.PENDING_REVIEW || p.getStatus() == PickupStatus.REJECTED;
                    return true;
                })
                .map(p -> new WorkerHistoryItemDto(
                        p.getId(),
                        "House " + p.getHousehold().getHouseNumber() + " • " + p.getHousehold().getLocality(),
                        p.getPickupDate(),
                        p.getSummaryText(),
                        p.getPlasticWeightKg(),
                        p.getBottleCount(),
                        p.getCoverCount(),
                        p.getSackType(),
                        p.getStatus().name(),
                        p.getVerificationSource().name(),
                        p.getWorkerBonusTokens(),
                        p.getTokensAwarded(),
                        p.getScalePhotoUrl() != null && !p.getScalePhotoUrl().isBlank(),
                        p.getCreatedAt()
                ))
                .toList();
    }

    @Transactional(readOnly = true)
    public WorkerCalendarDto getCalendar(Long userId) {
        Worker worker = requireWorker(userId);
        String wardName = worker.getWard() != null ? worker.getWard().getName() : "Assigned Ward";
        long houseCount = scopedHouseholds(worker).size();

        List<WorkerCalendarTaskDto> tasks = taskRepo.findByWorkerIdOrderByCreatedAtDesc(worker.getId()).stream()
                .map(t -> new WorkerCalendarTaskDto(
                        t.getId(),
                        t.getWardName(),
                        t.getWardName(),
                        t.getScheduleLabel(),
                        t.getTargetText(),
                        "ASSIGNED"
                ))
                .toList();

        return new WorkerCalendarDto(wardName, houseCount, tasks);
    }

    @Transactional(readOnly = true)
    public List<WorkerMessageDto> getMessages(Long userId) {
        Worker worker = requireWorker(userId);
        return messageRepo.findByWorkerIdOrderByCreatedAtDesc(worker.getId()).stream()
                .map(m -> new WorkerMessageDto(
                        m.getId(),
                        m.getSenderType(),
                        m.getSenderName(),
                        m.getBody(),
                        m.getBodyMl(),
                        m.isRead(),
                        m.getCreatedAt()
                ))
                .toList();
    }

    @Transactional
    public BroadcastAlertResponse broadcastPickupAlert(Long userId, BroadcastAlertRequest req) {
        Worker worker = requireWorker(userId);
        List<Household> households = scopedHouseholds(worker);
        String body = req.message().trim()
                + (req.note() != null && !req.note().isBlank() ? " — " + req.note().trim() : "")
                + " (" + req.pickupDate().trim() + ", " + req.timeSlot().trim() + ")";
        String bodyMl = req.includeMalayalam()
                ? "മാലിന്യ ശേഖരണ അറിയിപ്പ്: " + req.pickupDate().trim() + " (" + req.timeSlot().trim() + "). ദയവായി വൃത്തിയുള്ള പ്ലാസ്റ്റിക് തയ്യാറാക്കി വെക്കുക."
                : null;

        for (Household hh : households) {
            householdService.createNotification(
                    hh,
                    "Waste Pickup Alert",
                    "മാലിന്യ ശേഖരണ അറിയിപ്പ്",
                    body,
                    bodyMl != null ? bodyMl : body,
                    NotificationType.PICKUP
            );
        }

        WorkerMessage logMsg = new WorkerMessage();
        logMsg.setWorker(worker);
        logMsg.setSenderType("BROADCAST");
        logMsg.setSenderName((worker.getWard() != null ? worker.getWard().getName() : "Ward") + " Broadcast");
        logMsg.setBody("Sent: " + body);
        logMsg.setBodyMl(bodyMl);
        logMsg.setRead(true);
        logMsg.setCreatedAt(Instant.now());
        messageRepo.save(logMsg);

        return new BroadcastAlertResponse(households.size(), "Pickup alert sent to " + households.size() + " houses.");
    }

    @Transactional(readOnly = true)
    public WorkerHouseholdScanDto lookupHouseholdByQr(Long userId, String houseQrCode) {
        requireWorker(userId);
        Household hh = householdRepo.findByHouseQrCodeIgnoreCase(houseQrCode.trim())
                .orElseThrow(() -> ApiException.notFound("No household found for QR: " + houseQrCode));

        return new WorkerHouseholdScanDto(
                hh.getId(),
                hh.getHouseQrCode(),
                hh.getHouseNumber(),
                hh.getUser().getFullName(),
                hh.getLocality(),
                hh.getWard() != null ? hh.getWard().getName() : "-",
                hh.isVerified()
        );
    }

    @Transactional
    public CollectWasteResponse collectWaste(Long userId, CollectWasteRequest req) {
        Worker worker = requireWorker(userId);
        Household hh = householdRepo.findByHouseQrCodeIgnoreCase(req.houseQrCode().trim())
                .orElseThrow(() -> ApiException.notFound("No household found for QR: " + req.houseQrCode()));

        int bottles = Math.max(0, req.bottleCount());
        int covers = Math.max(0, req.coverCount());
        BigDecimal weightKg = req.actualWeightKg() != null && req.actualWeightKg().compareTo(BigDecimal.ZERO) > 0
                ? req.actualWeightKg()
                : (req.aiEstimatedKg() != null ? req.aiEstimatedKg() : BigDecimal.valueOf(bottles * 0.05 + covers * 0.01));

        // Deterministic reward formula matching screenshots:
        // Bottle = 50 pts, Milk Cover = 2 pts, Sack weight bonus = 10 pts/kg
        long houseTokens = (bottles * 50L) + (covers * 2L);
        if (req.sackType() != null && !req.sackType().isBlank() && weightKg.compareTo(BigDecimal.ZERO) > 0) {
            houseTokens += weightKg.multiply(new BigDecimal("10")).longValue();
        }
        long workerBonusTokens = Math.max(10L, Math.round(houseTokens * 0.04));

        StringBuilder summary = new StringBuilder();
        if (bottles > 0) summary.append("Plastic Bottles (").append(bottles).append(")");
        if (covers > 0) {
            if (!summary.isEmpty()) summary.append(", ");
            summary.append("Milk Covers (").append(covers).append(")");
        }
        if (req.sackType() != null && !req.sackType().isBlank()) {
            if (!summary.isEmpty()) summary.append(", ");
            summary.append(req.sackType()).append(" (").append(weightKg.setScale(1, RoundingMode.HALF_UP)).append(" kg)");
        }
        if (summary.isEmpty()) {
            summary.append("Dry Waste Collection");
        }

        PickupRecord r = new PickupRecord();
        r.setHousehold(hh);
        r.setWorker(worker);
        r.setPickupDate(LocalDate.now());
        r.setSummaryText(summary.toString());
        r.setWeightKg(weightKg);
        r.setPlasticWeightKg(weightKg);
        r.setBottleCount(bottles);
        r.setCoverCount(covers);
        r.setSackType(blankToNull(req.sackType()));
        r.setAiEstimatedKg(req.aiEstimatedKg());
        r.setScalePhotoUrl(req.hasScaleProof() ? "scale-proof://attached" : null);
        r.setVerificationSource(req.hasScaleProof() ? VerificationSource.SCALE_PHOTO : VerificationSource.AI_VISION);
        r.setTokensAwarded(houseTokens);
        r.setWorkerBonusTokens(workerBonusTokens);
        r.setTokensCredited(false);
        r.setStatus(PickupStatus.PENDING_REVIEW);
        r.setReviewNote(blankToNull(req.note()));
        r.setCreatedAt(Instant.now());
        r.setUpdatedAt(Instant.now());
        r = pickupRepo.save(r);

        householdService.createNotification(
                hh,
                "Pickup Submitted for Verification",
                "ശേഖരണം പരിശോധനയ്ക്കായി അയച്ചു",
                "Collected " + summary + ". Reward of " + houseTokens + " tokens will unlock after approval.",
                "ശേഖരണം (" + summary + ") രേഖപ്പെടുത്തി. അംഗീകാരത്തിന് ശേഷം " + houseTokens + " ടോക്കണുകൾ ലഭിക്കും.",
                NotificationType.PICKUP
        );

        int tokensPerRupee = configService.getInt("tokens_per_rupee", 10);
        return new CollectWasteResponse(
                r.getId(),
                "House " + hh.getHouseNumber(),
                hh.getUser().getFullName(),
                r.getPickupDate(),
                houseTokens,
                tokensToInr(houseTokens, tokensPerRupee),
                workerBonusTokens,
                tokensToInr(workerBonusTokens, tokensPerRupee),
                weightKg,
                req.hasScaleProof(),
                r.getStatus().name()
        );
    }

    @Transactional(readOnly = true)
    public WorkerProfileDto getProfile(Long userId) {
        Worker worker = requireWorker(userId);
        List<PickupRecord> pickups = pickupRepo.findByWorkerIdOrderByPickupDateDescCreatedAtDesc(worker.getId());
        int tokensPerRupee = configService.getInt("tokens_per_rupee", 10);

        LocalDate monthStart = LocalDate.now().withDayOfMonth(1);
        long housesThisMonth = pickups.stream()
                .filter(p -> !p.getPickupDate().isBefore(monthStart) && p.getStatus() != PickupStatus.REJECTED)
                .map(p -> p.getHousehold().getId())
                .distinct()
                .count();

        long bonusTokens = pickups.stream()
                .filter(p -> p.getStatus() != PickupStatus.REJECTED)
                .mapToLong(PickupRecord::getWorkerBonusTokens)
                .sum();

        Ward w = worker.getWard();
        return new WorkerProfileDto(
                worker.getId(),
                worker.getWorkerCode(),
                worker.getDisplayName(),
                worker.getUser() != null ? worker.getUser().getEmail() : null,
                worker.getPhone(),
                w != null ? w.getName() : "-",
                w != null ? w.getLocalBodyName() : "PachApp Local Body",
                worker.getVehicleId(),
                w != null ? w.getSupportPhone() : null,
                w != null ? w.getSupportEmail() : null,
                bonusTokens,
                tokensToInr(bonusTokens, tokensPerRupee),
                housesThisMonth,
                worker.getUser() != null ? worker.getUser().getPreferredLanguage() : "en"
        );
    }

    @Transactional
    public void updateLanguage(Long userId, String lang) {
        User user = userRepo.findById(userId)
                .orElseThrow(() -> ApiException.notFound("User not found."));
        user.setPreferredLanguage("ml".equalsIgnoreCase(lang) ? "ml" : "en");
        user.setUpdatedAt(Instant.now());
        userRepo.save(user);
    }

    private Worker requireWorker(Long userId) {
        return workerRepo.findByUserId(userId)
                .orElseThrow(() -> ApiException.forbidden("Worker profile not found for this account."));
    }

    private List<Household> scopedHouseholds(Worker worker) {
        List<Household> all = householdRepo.findAllByOrderByCreatedAtDesc();
        if (worker.getWard() == null) return all;
        List<Household> matched = all.stream()
                .filter(h -> h.getWard() != null && h.getWard().getId().equals(worker.getWard().getId()))
                .toList();
        return matched.isEmpty() ? all : matched;
    }

    private BigDecimal tokensToInr(long tokens, int tokensPerRupee) {
        if (tokensPerRupee <= 0) return BigDecimal.ZERO;
        return BigDecimal.valueOf(tokens).divide(BigDecimal.valueOf(tokensPerRupee), 2, RoundingMode.HALF_UP);
    }

    private String blankToNull(String val) {
        return (val == null || val.isBlank()) ? null : val.trim();
    }
}
