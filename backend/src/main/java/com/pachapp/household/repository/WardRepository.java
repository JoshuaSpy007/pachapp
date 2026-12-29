package com.pachapp.household.repository;

import com.pachapp.household.entity.Ward;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface WardRepository extends JpaRepository<Ward, Long> {
    Optional<Ward> findByCodeIgnoreCase(String code);
    List<Ward> findByActiveTrueOrderByNameAsc();
}
