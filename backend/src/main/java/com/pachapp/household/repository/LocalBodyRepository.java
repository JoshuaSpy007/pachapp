package com.pachapp.household.repository;

import com.pachapp.household.entity.LocalBody;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface LocalBodyRepository extends JpaRepository<LocalBody, Long> {
    Optional<LocalBody> findByCodeIgnoreCase(String code);
    List<LocalBody> findByDistrictIgnoreCaseOrderByCreatedAtDesc(String district);
    List<LocalBody> findAllByOrderByCreatedAtDesc();
    long countByDistrictIgnoreCase(String district);
}
