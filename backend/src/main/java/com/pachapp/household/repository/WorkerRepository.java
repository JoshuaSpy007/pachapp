package com.pachapp.household.repository;

import com.pachapp.household.entity.Worker;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface WorkerRepository extends JpaRepository<Worker, Long> {
    Optional<Worker> findByWorkerCodeIgnoreCase(String workerCode);
    Optional<Worker> findByUserId(Long userId);
    List<Worker> findAllByOrderByDisplayNameAsc();
}
