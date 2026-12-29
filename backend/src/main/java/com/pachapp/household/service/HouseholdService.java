package com.pachapp.household.service;

import com.pachapp.household.dto.HouseholdDtos.*;
import com.pachapp.household.entity.*;
import com.pachapp.household.exception.ApiException;
import com.pachapp.household.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.security.SecureRandom;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.TextStyle;
import java.time.temporal.ChronoUnit;
import java.util.*;

@Service
public class HouseholdService {

    private final SecureRandom random = new SecureRandom();

    private final HouseholdRepository householdRepo;
    private final UserRepository userRepo;
    private final PickupScheduleRepository scheduleRepo;
    private final PickupRecordRepository pickupRepo;
    private final RewardPartnerRepository partnerRepo;
    private final VoucherRepository voucherRepo;
    private final WalletTransactionRepository txRepo;
    private final NotificationRepository notifRepo;
    private final SupportTicketRepository ticketRepo;
    private final FeePaymentRepository feeRepo;
    private final AppConfigService configService;

    public HouseholdService(HouseholdRepository householdRepo,
                            UserRepository userRepo,
                            PickupScheduleRepository scheduleRepo,
                            PickupRecordRepository pickupRepo,
                            RewardPartnerRepository partnerRepo,
                            VoucherRepository voucherRepo,
                            WalletTransactionRepository txRepo,
                            NotificationRepository notifRepo,
                            SupportTicketRepository ticketRepo,
                            FeePaymentRepository feeRepo,
                            AppConfigService configService) {
        this.householdRepo = householdRepo;
        this.userRepo = userRepo;
        this.scheduleRepo = scheduleRepo;
        this.pickupRepo = pickupRepo;
        this.partnerRepo = partnerRepo;
        this.voucherRepo = voucherRepo;
        this.txRepo = txRepo;
        this.notifRepo = notifRepo;
        this.ticketRepo = ticketRepo;
        this.feeRepo = feeRepo;
        this.configService = configService;
    }

    @Transactional(readOnly = true)
    public DashboardResponse getDashboard(Long userId) {
        Household hh = requireHousehold(userId);
        User user = hh.getUser();
        Ward ward = hh.getWard();

        List<MonthlyPlasticBar> bars = computeThreeMonthUsage(hh.getId(), ward.getPlasticLimit3mKg());
        BigDecimal total3m = bars.stream().map(MonthlyPlasticBar::kg).reduce(BigDecimal.ZERO, BigDecimal::add);
        BigDecimal currentMonthKg = bars.isEmpty() ? BigDecimal.ZERO : bars.get(bars.size() - 1).kg();
        boolean aboveLimit = isAboveWardLimit(bars, ward.getPlasticLimit3mKg());

        PlasticAlertDto alert = new PlasticAlertDto(
                aboveLimit,
                currentMonthKg,
                total3m,
                ward.getPlasticLimit3mKg(),
                "3-month plastic waste exceeded ward limit. Please reduce.",
                "3 മാസത്തെ പ്ലാസ്റ്റിക് മാലിന്യം വാർഡ് പരിധി കവിഞ്ഞു. ദയവായി കുറയ്ക്കുക."
        );

        Optional<PickupSchedule> nextOpt = scheduleRepo
                .findFirstByHouseholdIdAndScheduledDateGreaterThanEqualAndAvailabilityStatusInOrderByScheduledDateAsc(
                        hh.getId(),
                        LocalDate.now(),
                        List.of(AvailabilityStatus.PENDING, AvailabilityStatus.AVAILABLE, AvailabilityStatus.RESCHEDULED)
                );

        NextPickupDto nextPickup = nextOpt.map(this::toNextPickupDto).orElse(null);
        long unread = notifRepo.countByHouseholdIdAndReadFalse(hh.getId());
        EcoImpactDto ecoImpact = computeEcoImpact(hh.getId());

        return new DashboardResponse(
                user.getFullName(),
                computeInitials(user.getFullName()),
                hh.isVerified(),
                hh.getHouseNumber(),
                hh.getLocality(),
                ward.getName(),
                ward.getLocalBodyName(),
                ward.getDistrict(),
                user.getPreferredLanguage(),
                hh.getTokenBalance(),
                configService.tokensToRupees(hh.getTokenBalance()),
                configService.getTokensPerRupee(),
                unread,
                alert,
                nextPickup,
                ecoImpact
        );
    }

    @Transactional(readOnly = true)
    public ProfileResponse getProfile(Long userId) {
        Household hh = requireHousehold(userId);
        User user = hh.getUser();
        Ward ward = hh.getWard();

        return new ProfileResponse(
                user.getId(),
                hh.getId(),
                user.getFullName(),
                computeInitials(user.getFullName()),
                user.getEmail(),
                user.getPhone(),
                hh.isVerified(),
                hh.getHouseNumber(),
                hh.getLocality(),
                ward.getName(),
                ward.getLocalBodyName(),
                ward.getDistrict(),
                hh.getHouseQrCode(),
                hh.getTokenBalance(),
                configService.tokensToRupees(hh.getTokenBalance()),
                ward.getMonthlyFeeAmount(),
                hh.isMonthlyFeePaid(),
                hh.getFeePaidUntil(),
                user.getPreferredLanguage(),
                toWardSummary(ward)
        );
    }

    @Transactional
    public Map<String, String> updateLanguage(Long userId, String language) {
        String normalized = AuthService.normalizeLang(language);
        User user = userRepo.findById(userId).orElseThrow(() -> ApiException.notFound("User not found."));
        user.setPreferredLanguage(normalized);
        user.setUpdatedAt(Instant.now());
        userRepo.save(user);
        return Map.of("preferredLanguage", normalized);
    }

    @Transactional
    public ProfileResponse updateProfile(Long userId, UpdateProfileRequest req) {
        Household hh = requireHousehold(userId);
        User user = hh.getUser();
        String phone = req.phone() != null && !req.phone().trim().isEmpty() ? req.phone().trim() : null;
        if (phone != null) {
            Optional<User> existing = userRepo.findByPhone(phone);
            if (existing.isPresent() && !existing.get().getId().equals(user.getId())) {
                throw ApiException.conflict("This phone number is already linked to another account.");
            }
        }
        user.setFullName(req.fullName().trim());
        user.setPhone(phone);
        user.setUpdatedAt(Instant.now());
        userRepo.save(user);

        hh.setHouseNumber(req.houseNumber().trim());
        hh.setLocality(req.locality().trim());
        hh.setUpdatedAt(Instant.now());
        householdRepo.save(hh);

        return getProfile(userId);
    }

    @Transactional(readOnly = true)
    public RescheduleSlotsResponse getRescheduleSlots(Long userId) {
        Household hh = requireHousehold(userId);
        LocalDate baseDate = scheduleRepo
                .findFirstByHouseholdIdAndScheduledDateGreaterThanEqualAndAvailabilityStatusInOrderByScheduledDateAsc(
                        hh.getId(),
                        LocalDate.now(),
                        List.of(AvailabilityStatus.PENDING, AvailabilityStatus.AVAILABLE, AvailabilityStatus.RESCHEDULED)
                )
                .map(PickupSchedule::getScheduledDate)
                .orElse(LocalDate.now());

        List<LocalDate> dates = configService.getRescheduleDayOffsets().stream()
                .map(baseDate::plusDays)
                .toList();
        return new RescheduleSlotsResponse(dates, configService.getAvailableTimeSlots());
    }

    @Transactional
    public NextPickupDto confirmAvailability(Long userId, Long scheduleId) {
        Household hh = requireHousehold(userId);
        PickupSchedule schedule = scheduleRepo.findById(scheduleId)
                .orElseThrow(() -> ApiException.notFound("Pickup schedule not found."));
        if (!schedule.getHousehold().getId().equals(hh.getId())) {
            throw ApiException.forbidden("You cannot modify another household's pickup schedule.");
        }
        schedule.setAvailabilityStatus(AvailabilityStatus.AVAILABLE);
        schedule.setUpdatedAt(Instant.now());
        schedule = scheduleRepo.save(schedule);

        createNotification(hh,
                "Pickup Confirmed",
                "ശേഖരണം സ്ഥിരീകരിച്ചു",
                "You confirmed availability for " + schedule.getScheduledDate() + " (" + schedule.getTimeSlot() + ").",
                schedule.getScheduledDate() + " (" + schedule.getTimeSlot() + ") ശേഖരണത്തിന് നിങ്ങൾ ലഭ്യമാണെന്ന് സ്ഥിരീകരിച്ചു.",
                NotificationType.PICKUP);

        return toNextPickupDto(schedule);
    }

    @Transactional
    public NextPickupDto reschedulePickup(Long userId, Long scheduleId, RescheduleRequest req) {
        Household hh = requireHousehold(userId);
        PickupSchedule schedule = scheduleRepo.findById(scheduleId)
                .orElseThrow(() -> ApiException.notFound("Pickup schedule not found."));
        if (!schedule.getHousehold().getId().equals(hh.getId())) {
            throw ApiException.forbidden("You cannot modify another household's pickup schedule.");
        }
        if (req.newDate() == null || req.newDate().isBefore(LocalDate.now())) {
            throw ApiException.badRequest("Please choose today or a future date.");
        }
        schedule.setScheduledDate(req.newDate());
        schedule.setTimeSlot(req.timeSlot().trim());
        schedule.setHouseholdNote(req.note() != null && !req.note().isBlank() ? req.note().trim() : null);
        schedule.setAvailabilityStatus(AvailabilityStatus.RESCHEDULED);
        schedule.setUpdatedAt(Instant.now());
        schedule = scheduleRepo.save(schedule);

        createNotification(hh,
                "Pickup Rescheduled",
                "ശേഖരണ തീയതി മാറ്റി",
                "Your waste pickup has been moved to " + schedule.getScheduledDate() + " (" + schedule.getTimeSlot() + ").",
                "നിങ്ങളുടെ മാലിന്യ ശേഖരണം " + schedule.getScheduledDate() + " (" + schedule.getTimeSlot() + ") എന്നതിലേക്ക് മാറ്റി.",
                NotificationType.PICKUP);

        return toNextPickupDto(schedule);
    }

    @Transactional(readOnly = true)
    public HistoryResponse getHistory(Long userId) {
        Household hh = requireHousehold(userId);
        Ward ward = hh.getWard();
        List<MonthlyPlasticBar> bars = computeThreeMonthUsage(hh.getId(), ward.getPlasticLimit3mKg());
        boolean aboveLimit = isAboveWardLimit(bars, ward.getPlasticLimit3mKg());

        List<PickupRecordDto> records = pickupRepo.findByHouseholdIdOrderByPickupDateDescCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toPickupRecordDto)
                .toList();

        return new HistoryResponse(
                hh.getHouseNumber(),
                hh.getLocality(),
                ward.getName(),
                ward.getPlasticLimit3mKg(),
                aboveLimit,
                bars,
                records
        );
    }

    @Transactional(readOnly = true)
    public WalletResponse getWallet(Long userId) {
        Household hh = requireHousehold(userId);
        long minRedeem = configService.getMinRedeemTokens();
        List<RewardPartnerDto> partners = partnerRepo.findByActiveTrueOrderByDisplayOrderAscNameAsc()
                .stream()
                .map(this::toPartnerDto)
                .toList();
        List<WalletTransactionDto> recent = txRepo.findTop5ByHouseholdIdOrderByCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toTxDto)
                .toList();

        return new WalletResponse(
                hh.getTokenBalance(),
                configService.tokensToRupees(hh.getTokenBalance()),
                configService.getTokensPerRupee(),
                minRedeem,
                hh.getTokenBalance() >= minRedeem,
                partners,
                recent
        );
    }

    @Transactional(readOnly = true)
    public List<WalletTransactionDto> getAllTransactions(Long userId) {
        Household hh = requireHousehold(userId);
        return txRepo.findByHouseholdIdOrderByCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toTxDto)
                .toList();
    }

    @Transactional
    public VoucherDto redeemVoucher(Long userId, RedeemVoucherRequest req) {
        Household hh = requireHousehold(userId);
        RewardPartner partner;
        if (req.partnerId() != null) {
            partner = partnerRepo.findById(req.partnerId())
                    .orElseThrow(() -> ApiException.notFound("Reward partner not found."));
        } else if (req.partnerCode() != null && !req.partnerCode().isBlank()) {
            partner = partnerRepo.findByCodeIgnoreCase(req.partnerCode().trim())
                    .orElseThrow(() -> ApiException.notFound("Reward partner not found."));
        } else {
            throw ApiException.badRequest("Please select a reward partner.");
        }

        if (!partner.isActive()) {
            throw ApiException.badRequest("This reward partner is currently unavailable.");
        }

        long defaultSpend = configService.getDefaultVoucherTokens();
        long minRequired = Math.max(configService.getMinRedeemTokens(), partner.getMinTokens());
        long tokensToSpend = req.tokensToSpend() != null ? req.tokensToSpend() : Math.min(defaultSpend, hh.getTokenBalance());

        if (tokensToSpend < minRequired) {
            throw ApiException.badRequest("Minimum " + minRequired + " tokens required to redeem at " + partner.getName() + ".");
        }
        if (tokensToSpend > partner.getMaxTokens()) {
            throw ApiException.badRequest("Maximum " + partner.getMaxTokens() + " tokens allowed per voucher for " + partner.getName() + ".");
        }
        if (hh.getTokenBalance() < tokensToSpend) {
            throw ApiException.badRequest("Insufficient token balance.");
        }

        long newBalance = hh.getTokenBalance() - tokensToSpend;
        hh.setTokenBalance(newBalance);
        hh.setUpdatedAt(Instant.now());
        householdRepo.save(hh);

        BigDecimal discountInr = configService.tokensToRupees(tokensToSpend);
        int validityDays = partner.getVoucherValidityDays() > 0
                ? partner.getVoucherValidityDays()
                : configService.getDefaultVoucherValidityDays();

        Voucher v = new Voucher();
        v.setHousehold(hh);
        v.setPartner(partner);
        v.setVoucherCode("PACH-VCH-" + partner.getCode().toUpperCase() + "-" + UUID.randomUUID().toString().replace("-", "").substring(0, 10).toUpperCase());
        v.setBackupCode(generateUniqueBackupCode());
        v.setTokensSpent(tokensToSpend);
        v.setDiscountInr(discountInr);
        v.setStatus(VoucherStatus.ACTIVE);
        v.setCreatedAt(Instant.now());
        v.setExpiresAt(Instant.now().plus(validityDays, ChronoUnit.DAYS));
        v = voucherRepo.save(v);

        WalletTransaction tx = new WalletTransaction();
        tx.setHousehold(hh);
        tx.setTxType(TransactionType.DEBIT);
        tx.setAmountTokens(tokensToSpend);
        tx.setBalanceAfter(newBalance);
        tx.setDescription("Voucher Redeemed • " + partner.getName());
        tx.setDescriptionMl("വൗച്ചർ റിഡീം ചെയ്തു • " + (partner.getNameMl() != null ? partner.getNameMl() : partner.getName()));
        tx.setReferenceType("VOUCHER");
        tx.setReferenceId(v.getId());
        tx.setCreatedAt(Instant.now());
        txRepo.save(tx);

        createNotification(hh,
                "Voucher Created",
                "വൗച്ചർ തയ്യാറായി",
                "₹" + discountInr + " voucher for " + partner.getName() + " is ready. Backup code: " + formatBackupCode(v.getBackupCode()),
                partner.getName() + " വൗച്ചർ (₹" + discountInr + ") തയ്യാറാണ്. ബാക്കപ്പ് കോഡ്: " + formatBackupCode(v.getBackupCode()),
                NotificationType.VOUCHER);

        return toVoucherDto(v);
    }

    @Transactional(readOnly = true)
    public List<VoucherDto> getVouchers(Long userId) {
        Household hh = requireHousehold(userId);
        return voucherRepo.findByHouseholdIdOrderByCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toVoucherDto)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<NotificationDto> getNotifications(Long userId) {
        Household hh = requireHousehold(userId);
        return notifRepo.findByHouseholdIdOrderByCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toNotifDto)
                .toList();
    }

    @Transactional
    public void markNotificationRead(Long userId, Long notifId) {
        Household hh = requireHousehold(userId);
        Notification n = notifRepo.findById(notifId)
                .orElseThrow(() -> ApiException.notFound("Notification not found."));
        if (!n.getHousehold().getId().equals(hh.getId())) {
            throw ApiException.forbidden("Access denied.");
        }
        n.setRead(true);
        notifRepo.save(n);
    }

    @Transactional
    public void markAllNotificationsRead(Long userId) {
        Household hh = requireHousehold(userId);
        List<Notification> list = notifRepo.findByHouseholdIdOrderByCreatedAtDesc(hh.getId());
        for (Notification n : list) {
            n.setRead(true);
        }
        notifRepo.saveAll(list);
    }

    @Transactional(readOnly = true)
    public SupportOverviewResponse getSupport(Long userId) {
        Household hh = requireHousehold(userId);
        List<SupportTicketDto> tickets = ticketRepo.findByHouseholdIdOrderByCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toTicketDto)
                .toList();
        return new SupportOverviewResponse(toWardSummary(hh.getWard()), tickets);
    }

    @Transactional
    public SupportTicketDto createSupportTicket(Long userId, CreateSupportTicketRequest req) {
        Household hh = requireHousehold(userId);
        SupportTicket t = new SupportTicket();
        t.setHousehold(hh);
        t.setWard(hh.getWard());
        t.setSubject(req.subject().trim());
        t.setMessage(req.message().trim());
        t.setStatus(SupportTicketStatus.OPEN);
        t.setCreatedAt(Instant.now());
        t.setUpdatedAt(Instant.now());
        t = ticketRepo.save(t);
        return toTicketDto(t);
    }

    @Transactional(readOnly = true)
    public FeeOverviewResponse getFeeOverview(Long userId) {
        Household hh = requireHousehold(userId);
        Ward ward = hh.getWard();
        List<FeePaymentDto> payments = feeRepo.findByHouseholdIdOrderByBillingMonthDescCreatedAtDesc(hh.getId())
                .stream()
                .map(this::toFeePaymentDto)
                .toList();
        return new FeeOverviewResponse(
                ward.getMonthlyFeeAmount(),
                hh.isMonthlyFeePaid(),
                hh.getFeePaidUntil(),
                hh.getHouseNumber(),
                ward.getName(),
                ward.getLocalBodyName(),
                payments
        );
    }

    public EcoImpactDto computeEcoImpact(Long householdId) {
        List<PickupRecord> records = pickupRepo.findByHouseholdIdOrderByPickupDateDescCreatedAtDesc(householdId);
        BigDecimal totalWeight = BigDecimal.ZERO;
        BigDecimal totalPlastic = BigDecimal.ZERO;
        int bottles = 0;
        int covers = 0;
        int count = 0;
        for (PickupRecord r : records) {
            if (r.getStatus() == PickupStatus.REJECTED) continue;
            count++;
            if (r.getWeightKg() != null) totalWeight = totalWeight.add(r.getWeightKg());
            if (r.getPlasticWeightKg() != null) totalPlastic = totalPlastic.add(r.getPlasticWeightKg());
            bottles += r.getBottleCount();
            covers += r.getCoverCount();
        }
        // Conservative recycling factor: ~2.5 kg CO2e saved per kg of plastic diverted
        BigDecimal co2 = totalPlastic.multiply(new BigDecimal("2.50"))
                .setScale(1, java.math.RoundingMode.HALF_UP);
        return new EcoImpactDto(totalWeight, totalPlastic, bottles, covers, count, co2);
    }

    public FeePaymentDto toFeePaymentDto(FeePayment f) {
        return new FeePaymentDto(
                f.getId(), f.getBillingMonth(), f.getAmountInr(), f.getPaymentMethod(),
                f.getReceiptNumber(), f.getStatus(), f.getCollectedBy(), f.getPaidAt()
        );
    }

    // ---- Shared Helper Methods ----
    public Household requireHousehold(Long userId) {
        return householdRepo.findByUserId(userId)
                .orElseThrow(() -> ApiException.notFound("Household profile not found for this user."));
    }

    public List<MonthlyPlasticBar> computeThreeMonthUsage(Long householdId, BigDecimal wardLimit) {
        YearMonth current = YearMonth.now();
        YearMonth startYm = current.minusMonths(2);
        LocalDate start = startYm.atDay(1);
        LocalDate end = current.atEndOfMonth();

        List<PickupRecord> records = pickupRepo.findByHouseholdIdAndPickupDateBetweenAndStatusNot(
                householdId, start, end, PickupStatus.REJECTED);

        Map<YearMonth, BigDecimal> totals = new LinkedHashMap<>();
        for (int i = 2; i >= 0; i--) {
            totals.put(current.minusMonths(i), BigDecimal.ZERO);
        }
        for (PickupRecord r : records) {
            YearMonth ym = YearMonth.from(r.getPickupDate());
            if (totals.containsKey(ym)) {
                BigDecimal kg = r.getPlasticWeightKg() != null ? r.getPlasticWeightKg() : BigDecimal.ZERO;
                totals.put(ym, totals.get(ym).add(kg));
            }
        }

        BigDecimal nearThreshold = wardLimit.multiply(new BigDecimal("0.90"));
        List<MonthlyPlasticBar> bars = new ArrayList<>();
        for (var entry : totals.entrySet()) {
            YearMonth ym = entry.getKey();
            BigDecimal kg = entry.getValue();
            String status = kg.compareTo(wardLimit) > 0
                    ? "ABOVE"
                    : (kg.compareTo(nearThreshold) >= 0 ? "NEAR" : "OK");
            bars.add(new MonthlyPlasticBar(
                    ym.toString(),
                    ym.getMonth().getDisplayName(TextStyle.SHORT, Locale.ENGLISH),
                    kg,
                    status
            ));
        }
        return bars;
    }

    public boolean isAboveWardLimit(List<MonthlyPlasticBar> bars, BigDecimal wardLimit) {
        return bars.stream().anyMatch(b -> b.kg().compareTo(wardLimit) > 0);
    }

    public Notification createNotification(Household hh, String title, String titleMl, String message, String messageMl, NotificationType type) {
        Notification n = new Notification();
        n.setHousehold(hh);
        n.setTitle(title);
        n.setTitleMl(titleMl);
        n.setMessage(message);
        n.setMessageMl(messageMl);
        n.setNotifType(type);
        n.setRead(false);
        n.setCreatedAt(Instant.now());
        return notifRepo.save(n);
    }

    public WardSummary toWardSummary(Ward w) {
        return new WardSummary(
                w.getId(), w.getCode(), w.getName(), w.getLocalBodyName(), w.getDistrict(),
                w.getPlasticLimit3mKg(), w.getMonthlyFeeAmount(),
                w.getSupportPhone(), w.getSupportEmail(), w.getOfficeHours(), w.getOfficeAddress()
        );
    }

    public NextPickupDto toNextPickupDto(PickupSchedule s) {
        Worker w = s.getWorker() != null ? s.getWorker() : s.getHousehold().getAssignedWorker();
        WorkerSummary ws = w != null ? new WorkerSummary(w.getId(), w.getWorkerCode(), w.getDisplayName(), w.getPhone()) : null;
        return new NextPickupDto(
                s.getId(),
                s.getScheduledDate(),
                s.getTimeSlot(),
                s.getAvailabilityStatus().name(),
                s.getHouseholdNote(),
                ws
        );
    }

    public PickupRecordDto toPickupRecordDto(PickupRecord r) {
        return new PickupRecordDto(
                r.getId(), r.getPickupDate(), r.getSummaryText(),
                r.getWeightKg(), r.getPlasticWeightKg(),
                r.getBottleCount(), r.getCoverCount(),
                r.getVerificationSource().name(), r.getPhotoUrl(),
                r.getTokensAwarded(), r.getStatus().name(), r.getReviewNote()
        );
    }

    public RewardPartnerDto toPartnerDto(RewardPartner p) {
        return new RewardPartnerDto(
                p.getId(), p.getCode(), p.getName(), p.getNameMl(),
                p.getSubtitle(), p.getSubtitleMl(), p.getIconKey(), p.getCategory(),
                p.getMinTokens(), p.getMaxTokens(), p.getVoucherValidityDays()
        );
    }

    public WalletTransactionDto toTxDto(WalletTransaction tx) {
        return new WalletTransactionDto(
                tx.getId(), tx.getTxType().name(), tx.getAmountTokens(), tx.getBalanceAfter(),
                tx.getDescription(), tx.getDescriptionMl(), tx.getReferenceType(), tx.getReferenceId(),
                tx.getCreatedAt()
        );
    }

    public VoucherDto toVoucherDto(Voucher v) {
        return new VoucherDto(
                v.getId(), v.getPartner().getId(), v.getPartner().getCode(),
                v.getPartner().getName(), v.getPartner().getNameMl(),
                v.getVoucherCode(), v.getBackupCode(),
                v.getTokensSpent(), v.getDiscountInr(), v.getStatus().name(),
                v.getExpiresAt(), v.getRedeemedAt(), v.getCreatedAt()
        );
    }

    public NotificationDto toNotifDto(Notification n) {
        return new NotificationDto(
                n.getId(), n.getTitle(), n.getTitleMl(), n.getMessage(), n.getMessageMl(),
                n.getNotifType().name(), n.isRead(), n.getCreatedAt()
        );
    }

    public SupportTicketDto toTicketDto(SupportTicket t) {
        return new SupportTicketDto(
                t.getId(), t.getHousehold().getId(), t.getWard().getName(),
                t.getSubject(), t.getMessage(), t.getStatus().name(), t.getResolutionNote(),
                t.getCreatedAt(), t.getUpdatedAt()
        );
    }

    private String generateUniqueBackupCode() {
        for (int i = 0; i < 30; i++) {
            String code = String.format("%06d", random.nextInt(1_000_000));
            if (!voucherRepo.existsByBackupCode(code)) {
                return code;
            }
        }
        throw new IllegalStateException("Could not generate unique backup code");
    }

    public static String formatBackupCode(String code) {
        if (code != null && code.length() == 6) {
            return code.substring(0, 3) + " " + code.substring(3);
        }
        return code;
    }

    public static String computeInitials(String fullName) {
        if (fullName == null || fullName.isBlank()) return "HH";
        String[] parts = fullName.trim().split("\\s+");
        if (parts.length == 1) {
            String s = parts[0].toUpperCase();
            return s.length() >= 2 ? s.substring(0, 2) : s;
        }
        return (parts[0].substring(0, 1) + parts[parts.length - 1].substring(0, 1)).toUpperCase();
    }
}
