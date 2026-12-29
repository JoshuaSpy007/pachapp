package com.pachapp.household.repository;

import com.pachapp.household.entity.WorkerTask;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface WorkerTaskRepository extends JpaRepository<WorkerTask, Long> {
    List<WorkerTask> findByLocalBodyIdOrderByCreatedAtDesc(Long localBodyId);
    List<WorkerTask> findByWorkerIdOrderByCreatedAtDesc(Long workerId);
    List<WorkerTask> findAllByOrderByCreatedAtDesc();
}
