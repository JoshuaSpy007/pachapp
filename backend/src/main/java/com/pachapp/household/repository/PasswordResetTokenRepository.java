package com.pachapp.household.repository;

import com.pachapp.household.entity.PasswordResetToken;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface PasswordResetTokenRepository extends JpaRepository<PasswordResetToken, Long> {
    List<PasswordResetToken> findByUserIdAndUsedAtIsNullOrderByCreatedAtDesc(Long userId);
}
