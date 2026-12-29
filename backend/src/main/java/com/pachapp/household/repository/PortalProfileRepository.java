package com.pachapp.household.repository;

import com.pachapp.household.entity.PortalProfile;
import com.pachapp.household.entity.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface PortalProfileRepository extends JpaRepository<PortalProfile, Long> {
    Optional<PortalProfile> findByUsernameIgnoreCase(String username);
    Optional<PortalProfile> findByUserId(Long userId);
    List<PortalProfile> findByPortalRoleOrderByCreatedAtDesc(Role portalRole);
    boolean existsByUsernameIgnoreCase(String username);
    long countByPortalRole(Role portalRole);
}
