package com.pachapp.household.repository;

import com.pachapp.household.entity.Household;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface HouseholdRepository extends JpaRepository<Household, Long> {
    Optional<Household> findByUserId(Long userId);
    Optional<Household> findByHouseQrCodeIgnoreCase(String houseQrCode);
    List<Household> findAllByOrderByCreatedAtDesc();
}
