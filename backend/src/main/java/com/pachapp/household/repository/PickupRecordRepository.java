package com.pachapp.household.repository;

import com.pachapp.household.entity.PickupRecord;
import com.pachapp.household.entity.PickupStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface PickupRecordRepository extends JpaRepository<PickupRecord, Long> {
    List<PickupRecord> findByHouseholdIdOrderByPickupDateDescCreatedAtDesc(Long householdId);
    List<PickupRecord> findByHouseholdIdAndPickupDateBetweenAndStatusNot(
            Long householdId, LocalDate start, LocalDate end, PickupStatus excludedStatus);
    List<PickupRecord> findByStatusOrderByCreatedAtDesc(PickupStatus status);
    List<PickupRecord> findByWorkerIdOrderByPickupDateDescCreatedAtDesc(Long workerId);
    List<PickupRecord> findAllByOrderByCreatedAtDesc();
    List<PickupRecord> findByPickupDate(LocalDate pickupDate);
    Optional<PickupRecord> findByExternalRefId(String externalRefId);
}
