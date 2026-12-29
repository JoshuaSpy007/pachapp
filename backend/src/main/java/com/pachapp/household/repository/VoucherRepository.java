package com.pachapp.household.repository;

import com.pachapp.household.entity.Voucher;
import com.pachapp.household.entity.VoucherStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface VoucherRepository extends JpaRepository<Voucher, Long> {
    List<Voucher> findByHouseholdIdOrderByCreatedAtDesc(Long householdId);
    Optional<Voucher> findByVoucherCode(String voucherCode);
    Optional<Voucher> findByBackupCode(String backupCode);
    boolean existsByBackupCode(String backupCode);
    List<Voucher> findByStatusAndExpiresAtBefore(VoucherStatus status, Instant cutoff);
}
