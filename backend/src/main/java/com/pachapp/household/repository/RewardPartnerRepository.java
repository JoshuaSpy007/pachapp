package com.pachapp.household.repository;

import com.pachapp.household.entity.RewardPartner;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface RewardPartnerRepository extends JpaRepository<RewardPartner, Long> {
    List<RewardPartner> findByActiveTrueOrderByDisplayOrderAscNameAsc();
    Optional<RewardPartner> findByCodeIgnoreCase(String code);
}
