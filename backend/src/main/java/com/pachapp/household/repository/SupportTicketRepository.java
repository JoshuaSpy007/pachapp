package com.pachapp.household.repository;

import com.pachapp.household.entity.SupportTicket;
import com.pachapp.household.entity.SupportTicketStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface SupportTicketRepository extends JpaRepository<SupportTicket, Long> {
    List<SupportTicket> findByHouseholdIdOrderByCreatedAtDesc(Long householdId);
    List<SupportTicket> findByStatusOrderByCreatedAtDesc(SupportTicketStatus status);
    List<SupportTicket> findAllByOrderByCreatedAtDesc();
}
