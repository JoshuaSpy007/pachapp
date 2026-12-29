package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "notifications")
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "household_id", nullable = false)
    private Household household;

    @Column(nullable = false, length = 160)
    private String title;

    @Column(name = "title_ml", length = 220)
    private String titleMl;

    @Column(nullable = false, length = 600)
    private String message;

    @Column(name = "message_ml", length = 800)
    private String messageMl;

    @Enumerated(EnumType.STRING)
    @Column(name = "notif_type", nullable = false, length = 40)
    private NotificationType notifType = NotificationType.SYSTEM;

    @Column(name = "is_read", nullable = false)
    private boolean read = false;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Household getHousehold() { return household; }
    public void setHousehold(Household household) { this.household = household; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getTitleMl() { return titleMl; }
    public void setTitleMl(String titleMl) { this.titleMl = titleMl; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public String getMessageMl() { return messageMl; }
    public void setMessageMl(String messageMl) { this.messageMl = messageMl; }
    public NotificationType getNotifType() { return notifType; }
    public void setNotifType(NotificationType notifType) { this.notifType = notifType; }
    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
