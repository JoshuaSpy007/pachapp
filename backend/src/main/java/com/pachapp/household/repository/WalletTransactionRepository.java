package com.pachapp.household.repository;

import com.pachapp.household.entity.WalletTransaction;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface WalletTransactionRepository extends JpaRepository<WalletTransaction, Long> {
    List<WalletTransaction> findTop5ByHouseholdIdOrderByCreatedAtDesc(Long householdId);
    List<WalletTransaction> findByHouseholdIdOrderByCreatedAtDesc(Long householdId);
}
