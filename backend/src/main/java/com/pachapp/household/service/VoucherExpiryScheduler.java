package com.pachapp.household.service;

import com.pachapp.household.entity.*;
import com.pachapp.household.repository.HouseholdRepository;
import com.pachapp.household.repository.VoucherRepository;
import com.pachapp.household.repository.WalletTransactionRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

@Component
public class VoucherExpiryScheduler {

    private static final Logger log = LoggerFactory.getLogger(VoucherExpiryScheduler.class);

    private final VoucherRepository voucherRepo;
    private final HouseholdRepository householdRepo;
    private final WalletTransactionRepository txRepo;
    private final HouseholdService householdService;

    public VoucherExpiryScheduler(VoucherRepository voucherRepo,
                                  HouseholdRepository householdRepo,
                                  WalletTransactionRepository txRepo,
                                  HouseholdService householdService) {
        this.voucherRepo = voucherRepo;
        this.householdRepo = householdRepo;
        this.txRepo = txRepo;
        this.householdService = householdService;
    }

    @Scheduled(cron = "${pachapp.scheduler.voucher-expiry-cron:0 */15 * * * *}")
    @Transactional
    public void expireAndRefundUnusedVouchers() {
        Instant now = Instant.now();
        List<Voucher> expired = voucherRepo.findByStatusAndExpiresAtBefore(VoucherStatus.ACTIVE, now);
        if (expired.isEmpty()) return;

        for (Voucher v : expired) {
            v.setStatus(VoucherStatus.EXPIRED);
            v.setRefundedAt(now);
            voucherRepo.save(v);

            Household hh = v.getHousehold();
            long newBalance = hh.getTokenBalance() + v.getTokensSpent();
            hh.setTokenBalance(newBalance);
            hh.setUpdatedAt(now);
            householdRepo.save(hh);

            WalletTransaction tx = new WalletTransaction();
            tx.setHousehold(hh);
            tx.setTxType(TransactionType.REFUND);
            tx.setAmountTokens(v.getTokensSpent());
            tx.setBalanceAfter(newBalance);
            tx.setDescription("Auto-Refund • Expired " + v.getPartner().getName() + " Voucher");
            tx.setDescriptionMl("ഓട്ടോ-റീഫണ്ട് • കാലാവധി കഴിഞ്ഞ വൗച്ചർ");
            tx.setReferenceType("REFUND");
            tx.setReferenceId(v.getId());
            tx.setCreatedAt(now);
            txRepo.save(tx);

            householdService.createNotification(hh,
                    "Voucher Auto-Refunded",
                    "വൗച്ചർ ടോക്കൺ തിരികെ നൽകി",
                    "Unused " + v.getPartner().getName() + " voucher expired. +" + v.getTokensSpent() + " tokens refunded to your wallet.",
                    "ഉപയോഗിക്കാത്ത വൗച്ചറിന് +" + v.getTokensSpent() + " ടോക്കണുകൾ തിരികെ ചേർത്തു.",
                    NotificationType.VOUCHER);
        }
        log.info("Expired and auto-refunded {} unused vouchers", expired.size());
    }
}
