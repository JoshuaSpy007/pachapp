package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "worker_messages")
public class WorkerMessage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "worker_id", nullable = false)
    private Worker worker;

    @Column(name = "sender_type", nullable = false, length = 30)
    private String senderType = "ADMIN"; // HOUSEHOLD | ADMIN | BROADCAST

    @Column(name = "sender_name", nullable = false, length = 150)
    private String senderName;

    @Column(nullable = false, length = 1000)
    private String body;

    @Column(name = "body_ml", length = 1200)
    private String bodyMl;

    @Column(name = "is_read", nullable = false)
    private boolean read = false;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Worker getWorker() { return worker; }
    public void setWorker(Worker worker) { this.worker = worker; }
    public String getSenderType() { return senderType; }
    public void setSenderType(String senderType) { this.senderType = senderType; }
    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }
    public String getBody() { return body; }
    public void setBody(String body) { this.body = body; }
    public String getBodyMl() { return bodyMl; }
    public void setBodyMl(String bodyMl) { this.bodyMl = bodyMl; }
    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
