package com.pachapp.household.service;

import com.pachapp.household.dto.HouseholdDtos.*;
import com.pachapp.household.dto.IntegrationDtos.*;
import com.pachapp.household.entity.*;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Service
public class IntegrationService {

    private final WardRepository wardRepo;
    private final WorkerRepository workerRepo;
    private final HouseholdRepository householdRepo;
    private final PickupScheduleRepository scheduleRepo;
    private final PickupRecordRepository pickupRepo;
    private final RewardPartnerRepository partnerRepo;
    private final VoucherRepository voucherRepo;
    private final WalletTransactionRepository txRepo;
    private final SupportTicketRepository ticketRepo;
    private final FeePaymentRepository feeRepo;
    private final HouseholdService householdService;

    public IntegrationService(WardRepository wardRepo,
                              WorkerRepository workerRepo,
                              HouseholdRepository householdRepo,
                              PickupScheduleRepository scheduleRepo,
                              PickupRecordRepository pickupRepo,
                              RewardPartnerRepository partnerRepo,
                              VoucherRepository voucherRepo,
                              WalletTransactionRepository txRepo,
                              SupportTicketRepository ticketRepo,
                              FeePaymentRepository feeRepo,
                              HouseholdService householdService) {
        this.wardRepo = wardRepo;
        this.workerRepo = workerRepo;
        this.householdRepo = householdRepo;
        this.scheduleRepo = scheduleRepo;
        this.pickupRepo = pickupRepo;
        this.partnerRepo = partnerRepo;
        this.voucherRepo = voucherRepo;
        this.txRepo = txRepo;
        this.ticketRepo = ticketRepo;
        this.feeRepo = feeRepo;
        this.householdService = householdService;
    }

    @Transactional
    public WardSummary upsertWard(UpsertWardRequest req) {
        Ward w = wardRepo.findByCodeIgnoreCase(req.code().trim()).orElseGet(Ward::new);
        w.setCode(req.code().trim().toUpperCase());
        w.setName(req.name().trim());
        w.setLocalBodyName(req.localBodyName().trim());
        w.setDistrict(req.district().trim());
        if (req.plasticLimit3mKg() != null) w.setPlasticLimit3mKg(req.plasticLimit3mKg());
        if (req.monthlyFeeAmount() != null) w.setMonthlyFeeAmount(req.monthlyFeeAmount());
        if (req.supportPhone() != null) w.setSupportPhone(req.supportPhone().trim());
        if (req.supportEmail() != null) w.setSupportEmail(req.supportEmail().trim());
        if (req.officeHours() != null) w.setOfficeHours(req.officeHours().trim());
        if (req.officeAddress() != null) w.setOfficeAddress(req.officeAddress().trim());
        if (req.active() != null) w.setActive(req.active());
        w.setUpdatedAt(Instant.now());
        w = wardRepo.save(w);
        return householdService.toWardSummary(w);
    }

    @Transactional
    public WorkerSummary upsertWorker(UpsertWorkerRequest req) {
        Worker worker = workerRepo.findByWorkerCodeIgnoreCase(req.workerCode().trim()).orElseGet(Worker::new);
        worker.setWorkerCode(req.workerCode().trim().toUpperCase());
        worker.setDisplayName(req.displayName().trim());
        if (req.phone() != null) worker.setPhone(req.phone().trim());
        if (req.wardCode() != null && !req.wardCode().isBlank()) {
            Ward ward = wardRepo.findByCodeIgnoreCase(req.wardCode().trim())
                    .orElseThrow(() -> ApiException.notFound("Ward not found: " + req.wardCode()));
            worker.setWard(ward);
        }
        if (req.active() != null) worker.setActive(req.active());
        worker = workerRepo.save(worker);
        return new WorkerSummary(worker.getId(), worker.getWorkerCode(), worker.getDisplayName(), worker.getPhone());
    }

    @Transactional
    public RewardPartnerDto upsertPartner(UpsertPartnerRequest req) {
        RewardPartner p = partnerRepo.findByCodeIgnoreCase(req.code().trim()).orElseGet(RewardPartner::new);
        p.setCode(req.code().trim().toUpperCase());
        p.setName(req.name().trim());
        if (req.nameMl() != null) p.setNameMl(req.nameMl().trim());
        p.setSubtitle(req.subtitle().trim());
        if (req.subtitleMl() != null) p.setSubtitleMl(req.subtitleMl().trim());
        if (req.iconKey() != null) p.setIconKey(req.iconKey().trim());
        if (req.category() != null) p.setCategory(req.category().trim());
        if (req.minTokens() != null) p.setMinTokens(req.minTokens());
        if (req.maxTokens() != null) p.setMaxTokens(req.maxTokens());
        if (req.voucherValidityDays() != null) p.setVoucherValidityDays(req.voucherValidityDays());
        if (req.active() != null) p.setActive(req.active());
        if (req.displayOrder() != null) p.setDisplayOrder(req.displayOrder());
        p = partnerRepo.save(p);
        return householdService.toPartnerDto(p);
    }

    @Transactional
    public WorkerHouseholdLookupResponse updateHouseholdStatus(String houseQrOrId, UpdateHouseholdStatusRequest req) {
        Household hh = resolveHousehold(houseQrOrId);
        if (req.verified() != null) hh.setVerified(req.verified());
        if (req.monthlyFeePaid() != null) hh.setMonthlyFeePaid(req.monthlyFeePaid());
        if (req.feePaidUntil() != null) hh.setFeePaidUntil(req.feePaidUntil());
        if (req.assignedWorkerCode() != null && !req.assignedWorkerCode().isBlank()) {
            Worker w = workerRepo.findByWorkerCodeIgnoreCase(req.assignedWorkerCode().trim())
                    .orElseThrow(() -> ApiException.notFound("Worker not found: " + req.assignedWorkerCode()));
            hh.setAssignedWorker(w);
        }
        hh.setUpdatedAt(Instant.now());
        hh = householdRepo.save(hh);
        return toWorkerLookup(hh);
    }

    @Transactional(readOnly = true)
    public WorkerHouseholdLookupResponse lookupHouseholdByQr(String houseQrCode) {
        return toWorkerLookup(resolveHousehold(houseQrCode));
    }

    @Transactional(readOnly = true)
    public List<WorkerScheduleItemResponse> getWorkerSchedules(String workerCode) {
        return scheduleRepo
                .findByWorkerWorkerCodeIgnoreCaseAndScheduledDateGreaterThanEqualOrderByScheduledDateAsc(
                        workerCode.trim(), LocalDate.now().minusDays(1))
                .stream()
                .map(s -> new WorkerScheduleItemResponse(
                        s.getId(),
                        s.getHousehold().getHouseQrCode(),
                        s.getHousehold().getUser().getFullName(),
                        s.getHousehold().getHouseNumber(),
                        s.getHousehold().getLocality(),
                        s.getScheduledDate(),
                        s.getTimeSlot(),
                        s.getAvailabilityStatus().name(),
                        s.getHouseholdNote()
                ))
                .toList();
    }

    @Transactional
    public NextPickupDto createOrUpdateSchedule(CreateScheduleRequest req) {
        if (req.externalRefId() != null && !req.externalRefId().isBlank()) {
            Optional<PickupSchedule> existing = scheduleRepo.findByExternalRefId(req.externalRefId().trim());
            if (existing.isPresent()) {
                return householdService.toNextPickupDto(existing.get());
            }
        }
        Household hh = resolveHousehold(req.houseQrCode());
        Worker worker = null;
        if (req.workerCode() != null && !req.workerCode().isBlank()) {
            worker = workerRepo.findByWorkerCodeIgnoreCase(req.workerCode().trim())
                    .orElseThrow(() -> ApiException.notFound("Worker not found: " + req.workerCode()));
        } else {
            worker = hh.getAssignedWorker();
        }

        PickupSchedule s = new PickupSchedule();
        s.setHousehold(hh);
        s.setWorker(worker);
        s.setScheduledDate(req.scheduledDate());
        s.setTimeSlot(req.timeSlot().trim());
        s.setAvailabilityStatus(AvailabilityStatus.PENDING);
        s.setExternalRefId(blankToNull(req.externalRefId()));
        s.setCreatedAt(Instant.now());
        s.setUpdatedAt(Instant.now());
        s = scheduleRepo.save(s);

        householdService.createNotification(hh,
                "Next Pickup Scheduled",
                "അടുത്ത മാലിന്യ ശേഖരണം നിശ്ചയിച്ചു",
                "Your waste pickup is scheduled for " + s.getScheduledDate() + " (" + s.getTimeSlot() + ").",
                "അടുത്ത ശേഖരണം " + s.getScheduledDate() + " (" + s.getTimeSlot() + ") ആണ്.",
                NotificationType.PICKUP);

        return householdService.toNextPickupDto(s);
    }

    @Transactional
    public PickupRecordDto submitPickup(SubmitPickupRequest req) {
        if (req.externalRefId() != null && !req.externalRefId().isBlank()) {
            Optional<PickupRecord> existing = pickupRepo.findByExternalRefId(req.externalRefId().trim());
            if (existing.isPresent()) {
                return householdService.toPickupRecordDto(existing.get());
            }
        }

        Household hh = resolveHousehold(req.houseQrCode());
        Worker worker = null;
        if (req.workerCode() != null && !req.workerCode().isBlank()) {
            worker = workerRepo.findByWorkerCodeIgnoreCase(req.workerCode().trim())
                    .orElseThrow(() -> ApiException.notFound("Worker not found: " + req.workerCode()));
        } else {
            worker = hh.getAssignedWorker();
        }

        PickupRecord r = new PickupRecord();
        r.setHousehold(hh);
        r.setWorker(worker);
        if (req.scheduleId() != null) {
            PickupSchedule sched = scheduleRepo.findById(req.scheduleId()).orElse(null);
            if (sched != null) {
                r.setSchedule(sched);
                sched.setAvailabilityStatus(AvailabilityStatus.COMPLETED);
                sched.setUpdatedAt(Instant.now());
                scheduleRepo.save(sched);
            }
        }
        r.setPickupDate(req.pickupDate() != null ? req.pickupDate() : LocalDate.now());
        r.setWeightKg(req.weightKg() != null ? req.weightKg() : BigDecimal.ZERO);
        r.setPlasticWeightKg(req.plasticWeightKg() != null ? req.plasticWeightKg() : r.getWeightKg());
        r.setBottleCount(req.bottleCount() != null ? req.bottleCount() : 0);
        r.setCoverCount(req.coverCount() != null ? req.coverCount() : 0);
        r.setVerificationSource(parseSource(req.verificationSource()));
        r.setPhotoUrl(blankToNull(req.photoUrl()));
        r.setSummaryText(buildSummaryText(req.summaryText(), r));
        r.setTokensAwarded(req.tokensAwarded() != null ? Math.max(0L, req.tokensAwarded()) : 0L);
        r.setStatus(PickupStatus.PENDING_REVIEW);
        r.setExternalRefId(blankToNull(req.externalRefId()));
        r.setCreatedAt(Instant.now());
        r.setUpdatedAt(Instant.now());
        r = pickupRepo.save(r);

        if (Boolean.TRUE.equals(req.autoApprove())) {
            approveAndCredit(r, "AUTO_SYSTEM", "Auto-approved on submission");
        } else {
            householdService.createNotification(hh,
                    "Pickup Logged",
                    "ശേഖരണം രേഖപ്പെടുത്തി",
                    "Pickup on " + r.getPickupDate() + " (" + r.getSummaryText() + ") is pending review.",
                    r.getPickupDate() + "-ലെ ശേഖരണം (" + r.getSummaryText() + ") പരിശോധനയിലാണ്.",
                    NotificationType.PICKUP);
        }
        checkAndAlertPlasticLimit(hh);
        return householdService.toPickupRecordDto(r);
    }

    @Transactional
    public PickupRecordDto reviewPickup(Long pickupId, ReviewPickupRequest req) {
        PickupRecord r = pickupRepo.findById(pickupId)
                .orElseThrow(() -> ApiException.notFound("Pickup record not found."));

        PickupStatus target;
        try {
            target = PickupStatus.valueOf(req.status().trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            throw ApiException.badRequest("Status must be APPROVED or REJECTED.");
        }

        if (req.tokensAwarded() != null) {
            r.setTokensAwarded(Math.max(0L, req.tokensAwarded()));
        }
        r.setReviewedBy(blankToNull(req.reviewedBy()));
        r.setReviewNote(blankToNull(req.reviewNote()));
        r.setReviewedAt(Instant.now());
        r.setUpdatedAt(Instant.now());

        if (target == PickupStatus.APPROVED) {
            approveAndCredit(r, r.getReviewedBy(), r.getReviewNote());
        } else if (target == PickupStatus.REJECTED) {
            r.setStatus(PickupStatus.REJECTED);
            pickupRepo.save(r);
            householdService.createNotification(r.getHousehold(),
                    "Pickup Needs Review",
                    "ശേഖരണം നിരസിച്ചു",
                    "Your pickup on " + r.getPickupDate() + " was rejected." + (r.getReviewNote() != null ? " Note: " + r.getReviewNote() : ""),
                    r.getPickupDate() + "-ലെ ശേഖരണം അംഗീകരിച്ചില്ല.",
                    NotificationType.PICKUP);
        } else {
            throw ApiException.badRequest("Status must be APPROVED or REJECTED.");
        }
        checkAndAlertPlasticLimit(r.getHousehold());
        return householdService.toPickupRecordDto(r);
    }

    @Transactional
    public PickupRecordDto applyAiAnalysis(Long pickupId, AiAnalysisRequest req) {
        PickupRecord r = pickupRepo.findById(pickupId)
                .orElseThrow(() -> ApiException.notFound("Pickup record not found."));
        if (req.plasticWeightKg() != null) r.setPlasticWeightKg(req.plasticWeightKg());
        if (req.weightKg() != null) r.setWeightKg(req.weightKg());
        if (req.bottleCount() != null) r.setBottleCount(req.bottleCount());
        if (req.coverCount() != null) r.setCoverCount(req.coverCount());
        if (req.photoUrl() != null) r.setPhotoUrl(req.photoUrl());
        if (req.suggestedTokens() != null && !r.isTokensCredited()) {
            r.setTokensAwarded(Math.max(0L, req.suggestedTokens()));
        }
        r.setVerificationSource(VerificationSource.AI_VISION);
        r.setSummaryText(buildSummaryText(req.summaryText(), r));
        r.setUpdatedAt(Instant.now());
        r = pickupRepo.save(r);
        checkAndAlertPlasticLimit(r.getHousehold());
        return householdService.toPickupRecordDto(r);
    }

    @Transactional(readOnly = true)
    public VoucherVerificationResponse verifyVoucher(PartnerVoucherLookupRequest req) {
        Voucher v = resolveVoucher(req.voucherCode(), req.backupCode());
        boolean expired = v.getExpiresAt().isBefore(Instant.now());
        boolean valid = v.getStatus() == VoucherStatus.ACTIVE && !expired;
        String reason = valid ? "OK" : (expired ? "EXPIRED" : v.getStatus().name());
        return toVerificationResponse(v, valid, reason);
    }

    @Transactional
    public VoucherVerificationResponse redeemPartnerVoucher(PartnerVoucherRedeemRequest req) {
        Voucher v = resolveVoucher(req.voucherCode(), req.backupCode());
        if (v.getStatus() != VoucherStatus.ACTIVE) {
            throw ApiException.conflict("Voucher is not active (status: " + v.getStatus() + ").");
        }
        if (v.getExpiresAt().isBefore(Instant.now())) {
            throw ApiException.conflict("Voucher has expired.");
        }
        v.setStatus(VoucherStatus.REDEEMED);
        v.setRedeemedAt(Instant.now());
        v.setRedeemedByPartnerRef(blankToNull(req.partnerRef()));
        v = voucherRepo.save(v);

        householdService.createNotification(v.getHousehold(),
                "Voucher Used",
                "വൗച്ചർ ഉപയോഗിച്ചു",
                "Your ₹" + v.getDiscountInr() + " voucher at " + v.getPartner().getName() + " was successfully redeemed.",
                v.getPartner().getName() + " വൗച്ചർ (₹" + v.getDiscountInr() + ") വിജയകരമായി ഉപയോഗിച്ചു.",
                NotificationType.VOUCHER);

        return toVerificationResponse(v, true, "REDEEMED");
    }

    @Transactional
    public NotificationDto pushNotification(PushNotificationRequest req) {
        Household hh = resolveHousehold(req.houseQrCode());
        NotificationType type = NotificationType.SYSTEM;
        if (req.type() != null) {
            try {
                type = NotificationType.valueOf(req.type().trim().toUpperCase());
            } catch (IllegalArgumentException ignored) {}
        }
        Notification saved = householdService.createNotification(
                hh,
                req.title().trim(),
                blankToNull(req.titleMl()),
                req.message().trim(),
                blankToNull(req.messageMl()),
                type
        );
        return householdService.toNotifDto(saved);
    }

    @Transactional(readOnly = true)
    public List<SupportTicketDto> listSupportTickets(String status) {
        List<SupportTicket> list;
        if (status != null && !status.isBlank()) {
            list = ticketRepo.findByStatusOrderByCreatedAtDesc(SupportTicketStatus.valueOf(status.trim().toUpperCase()));
        } else {
            list = ticketRepo.findAllByOrderByCreatedAtDesc();
        }
        return list.stream().map(householdService::toTicketDto).toList();
    }

    @Transactional
    public SupportTicketDto resolveSupportTicket(Long id, ResolveTicketRequest req) {
        SupportTicket t = ticketRepo.findById(id)
                .orElseThrow(() -> ApiException.notFound("Support ticket not found."));
        t.setStatus(SupportTicketStatus.valueOf(req.status().trim().toUpperCase()));
        t.setResolutionNote(blankToNull(req.resolutionNote()));
        t.setUpdatedAt(Instant.now());
        t = ticketRepo.save(t);
        householdService.createNotification(t.getHousehold(),
                "Support Ticket Updated",
                "സപ്പോർട്ട് ടിക്കറ്റ് അപ്ഡേറ്റ് ചെയ്തു",
                "Ticket \"" + t.getSubject() + "\" is now " + t.getStatus().name() + ".",
                "നിങ്ങളുടെ അഭ്യർത്ഥന \"" + t.getSubject() + "\" സ്റ്റാറ്റസ്: " + t.getStatus().name(),
                NotificationType.SUPPORT);
        return householdService.toTicketDto(t);
    }

    @Transactional
    public FeePaymentDto recordFeePayment(RecordFeePaymentRequest req) {
        Household hh = resolveHousehold(req.houseQrCode());
        if (req.receiptNumber() != null && !req.receiptNumber().isBlank()) {
            Optional<FeePayment> existing = feeRepo.findByReceiptNumber(req.receiptNumber().trim());
            if (existing.isPresent()) {
                return householdService.toFeePaymentDto(existing.get());
            }
        }
        String receipt = (req.receiptNumber() != null && !req.receiptNumber().isBlank())
                ? req.receiptNumber().trim().toUpperCase()
                : "PACH-FEE-" + java.util.UUID.randomUUID().toString().replace("-", "").substring(0, 8).toUpperCase();

        FeePayment f = new FeePayment();
        f.setHousehold(hh);
        f.setWard(hh.getWard());
        f.setBillingMonth(req.billingMonth().trim());
        f.setAmountInr(req.amountInr() != null ? req.amountInr() : hh.getWard().getMonthlyFeeAmount());
        f.setPaymentMethod(req.paymentMethod() != null && !req.paymentMethod().isBlank()
                ? req.paymentMethod().trim().toUpperCase() : "CASH_WORKER");
        f.setReceiptNumber(receipt);
        f.setStatus("PAID");
        f.setCollectedBy(blankToNull(req.collectedBy()));
        f.setPaidAt(Instant.now());
        f.setCreatedAt(Instant.now());
        f = feeRepo.save(f);

        hh.setMonthlyFeePaid(true);
        try {
            java.time.YearMonth ym = java.time.YearMonth.parse(f.getBillingMonth());
            hh.setFeePaidUntil(ym.atEndOfMonth());
        } catch (Exception ignored) {}
        hh.setUpdatedAt(Instant.now());
        householdRepo.save(hh);

        householdService.createNotification(hh,
                "Monthly Fee Receipt Ready",
                "മാസ ഫീസ് രസീത് തയ്യാർ",
                "₹" + f.getAmountInr() + " fee for " + f.getBillingMonth() + " received. Receipt: " + receipt,
                f.getBillingMonth() + " മാസത്തെ ₹" + f.getAmountInr() + " ഫീസ് ലഭിച്ചു. രസീത്: " + receipt,
                NotificationType.SYSTEM);

        return householdService.toFeePaymentDto(f);
    }

    private void approveAndCredit(PickupRecord r, String reviewer, String note) {
        r.setStatus(PickupStatus.APPROVED);
        r.setReviewedBy(reviewer);
        r.setReviewNote(note);
        r.setReviewedAt(Instant.now());

        if (!r.isTokensCredited() && r.getTokensAwarded() > 0) {
            Household hh = r.getHousehold();
            long newBalance = hh.getTokenBalance() + r.getTokensAwarded();
            hh.setTokenBalance(newBalance);
            hh.setUpdatedAt(Instant.now());
            householdRepo.save(hh);

            WalletTransaction tx = new WalletTransaction();
            tx.setHousehold(hh);
            tx.setTxType(TransactionType.CREDIT);
            tx.setAmountTokens(r.getTokensAwarded());
            tx.setBalanceAfter(newBalance);
            tx.setDescription("Pickup Reward • " + r.getSummaryText());
            tx.setDescriptionMl("ശേഖരണ റിവാർഡ് • " + r.getSummaryText());
            tx.setReferenceType("PICKUP");
            tx.setReferenceId(r.getId());
            tx.setCreatedAt(Instant.now());
            txRepo.save(tx);

            r.setTokensCredited(true);

            householdService.createNotification(hh,
                    "Tokens Credited!",
                    "ടോക്കണുകൾ ലഭിച്ചു!",
                    "+" + r.getTokensAwarded() + " tokens added for your pickup on " + r.getPickupDate() + ".",
                    r.getPickupDate() + "-ലെ ശേഖരണത്തിന് +" + r.getTokensAwarded() + " ടോക്കണുകൾ ചേർത്തു.",
                    NotificationType.REWARD);
        }
        pickupRepo.save(r);
    }

    private void checkAndAlertPlasticLimit(Household hh) {
        var bars = householdService.computeThreeMonthUsage(hh.getId(), hh.getWard().getPlasticLimit3mKg());
        if (householdService.isAboveWardLimit(bars, hh.getWard().getPlasticLimit3mKg())) {
            householdService.createNotification(hh,
                    "High Plastic Usage Alert",
                    "ഉയർന്ന പ്ലാസ്റ്റിക് ഉപയോഗ മുന്നറിയിപ്പ്",
                    "3-month plastic waste exceeded your ward limit (" + hh.getWard().getPlasticLimit3mKg() + " kg). Please reduce.",
                    "3 മാസത്തെ പ്ലാസ്റ്റിക് മാലിന്യം വാർഡ് പരിധി (" + hh.getWard().getPlasticLimit3mKg() + " kg) കവിഞ്ഞു.",
                    NotificationType.PLASTIC_ALERT);
        }
    }

    private Household resolveHousehold(String qrOrId) {
        String val = qrOrId.trim();
        Optional<Household> byQr = householdRepo.findByHouseQrCodeIgnoreCase(val);
        if (byQr.isPresent()) return byQr.get();
        try {
            long id = Long.parseLong(val);
            return householdRepo.findById(id)
                    .orElseThrow(() -> ApiException.notFound("Household not found: " + val));
        } catch (NumberFormatException ignored) {
            throw ApiException.notFound("Household not found for QR code: " + val);
        }
    }

    private Voucher resolveVoucher(String voucherCode, String backupCode) {
        if (voucherCode != null && !voucherCode.isBlank()) {
            return voucherRepo.findByVoucherCode(voucherCode.trim())
                    .orElseThrow(() -> ApiException.notFound("Voucher not found."));
        }
        if (backupCode != null && !backupCode.isBlank()) {
            String clean = backupCode.replaceAll("\\s+", "");
            return voucherRepo.findByBackupCode(clean)
                    .orElseThrow(() -> ApiException.notFound("Voucher not found for backup code."));
        }
        throw ApiException.badRequest("Provide voucherCode or backupCode.");
    }

    private VoucherVerificationResponse toVerificationResponse(Voucher v, boolean valid, String reason) {
        return new VoucherVerificationResponse(
                valid, reason, v.getId(), v.getPartner().getCode(), v.getPartner().getName(),
                v.getVoucherCode(), v.getBackupCode(), v.getTokensSpent(), v.getDiscountInr(),
                v.getStatus().name(), v.getExpiresAt(),
                v.getHousehold().getUser().getFullName(), v.getHousehold().getHouseNumber()
        );
    }

    private WorkerHouseholdLookupResponse toWorkerLookup(Household hh) {
        return new WorkerHouseholdLookupResponse(
                hh.getId(), hh.getHouseQrCode(), hh.getUser().getFullName(), hh.getUser().getPhone(),
                hh.getHouseNumber(), hh.getLocality(), hh.getWard().getCode(), hh.getWard().getName(),
                hh.isVerified(), hh.isMonthlyFeePaid(), hh.getTokenBalance(),
                hh.getAssignedWorker() != null ? hh.getAssignedWorker().getWorkerCode() : null
        );
    }

    private static VerificationSource parseSource(String raw) {
        if (raw == null || raw.isBlank()) return VerificationSource.MANUAL_COUNT;
        try {
            return VerificationSource.valueOf(raw.trim().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return VerificationSource.MANUAL_COUNT;
        }
    }

    private static String buildSummaryText(String explicit, PickupRecord r) {
        if (explicit != null && !explicit.isBlank()) return explicit.trim();
        if (r.getBottleCount() > 0 || r.getCoverCount() > 0) {
            StringBuilder sb = new StringBuilder();
            if (r.getBottleCount() > 0) sb.append(r.getBottleCount()).append(" Bottles");
            if (r.getCoverCount() > 0) {
                if (!sb.isEmpty()) sb.append(", ");
                sb.append(r.getCoverCount()).append(" Covers");
            }
            return sb.toString();
        }
        String src = switch (r.getVerificationSource()) {
            case SCALE_PHOTO -> "Scale Photo";
            case AI_VISION -> "AI Vision";
            case MANUAL_COUNT -> "Manual Count";
        };
        return r.getWeightKg() + " kg • " + src;
    }

    private static String blankToNull(String val) {
        if (val == null || val.trim().isEmpty()) return null;
        return val.trim();
    }
}
