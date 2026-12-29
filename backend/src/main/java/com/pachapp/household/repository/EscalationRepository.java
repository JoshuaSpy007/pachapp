package com.pachapp.household.repository;

import com.pachapp.household.entity.Escalation;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface EscalationRepository extends JpaRepository<Escalation, Long> {
    List<Escalation> findByDistrictIgnoreCaseOrderByCreatedAtDesc(String district);
    List<Escalation> findAllByOrderByCreatedAtDesc();
    List<Escalation> findByLocalBodyIdOrderByCreatedAtDesc(Long localBodyId);
    Optional<Escalation> findBySupportTicketId(Long supportTicketId);
    long countByDistrictIgnoreCaseAndStatusNot(String district, String excludedStatus);
    long countByStatusNot(String excludedStatus);
}
