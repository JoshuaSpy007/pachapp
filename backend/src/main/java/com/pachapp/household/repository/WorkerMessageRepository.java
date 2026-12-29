package com.pachapp.household.repository;

import com.pachapp.household.entity.WorkerMessage;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface WorkerMessageRepository extends JpaRepository<WorkerMessage, Long> {
    List<WorkerMessage> findByWorkerIdOrderByCreatedAtDesc(Long workerId);
    long countByWorkerIdAndReadFalse(Long workerId);
}
