package com.pachapp.household.repository;

import com.pachapp.household.entity.FeePayment;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface FeePaymentRepository extends JpaRepository<FeePayment, Long> {
    List<FeePayment> findByHouseholdIdOrderByBillingMonthDescCreatedAtDesc(Long householdId);
    Optional<FeePayment> findByReceiptNumber(String receiptNumber);
}
