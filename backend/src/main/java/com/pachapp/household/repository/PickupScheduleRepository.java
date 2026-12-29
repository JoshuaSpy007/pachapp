package com.pachapp.household.repository;

import com.pachapp.household.entity.AvailabilityStatus;
import com.pachapp.household.entity.PickupSchedule;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface PickupScheduleRepository extends JpaRepository<PickupSchedule, Long> {
    Optional<PickupSchedule> findFirstByHouseholdIdAndScheduledDateGreaterThanEqualAndAvailabilityStatusInOrderByScheduledDateAsc(
            Long householdId, LocalDate fromDate, List<AvailabilityStatus> statuses);

    List<PickupSchedule> findByWorkerWorkerCodeIgnoreCaseAndScheduledDateGreaterThanEqualOrderByScheduledDateAsc(
            String workerCode, LocalDate fromDate);

    Optional<PickupSchedule> findByExternalRefId(String externalRefId);
}
