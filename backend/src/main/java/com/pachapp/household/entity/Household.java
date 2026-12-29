package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(name = "households")
public class Household {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "ward_id", nullable = false)
    private Ward ward;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_worker_id")
    private Worker assignedWorker;

    @Column(name = "house_number", nullable = false, length = 80)
    private String houseNumber;

    @Column(nullable = false, length = 150)
    private String locality;

    @Column(name = "house_qr_code", nullable = false, unique = true, length = 100)
    private String houseQrCode;

    @Column(nullable = false)
    private boolean verified = false;

    @Column(name = "monthly_fee_paid", nullable = false)
    private boolean monthlyFeePaid = false;

    @Column(name = "fee_paid_until")
    private LocalDate feePaidUntil;

    @Column(name = "token_balance", nullable = false)
    private long tokenBalance = 0L;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public User getUser() { return user; }
    public void setUser(User user) { this.user = user; }
    public Ward getWard() { return ward; }
    public void setWard(Ward ward) { this.ward = ward; }
    public Worker getAssignedWorker() { return assignedWorker; }
    public void setAssignedWorker(Worker assignedWorker) { this.assignedWorker = assignedWorker; }
    public String getHouseNumber() { return houseNumber; }
    public void setHouseNumber(String houseNumber) { this.houseNumber = houseNumber; }
    public String getLocality() { return locality; }
    public void setLocality(String locality) { this.locality = locality; }
    public String getHouseQrCode() { return houseQrCode; }
    public void setHouseQrCode(String houseQrCode) { this.houseQrCode = houseQrCode; }
    public boolean isVerified() { return verified; }
    public void setVerified(boolean verified) { this.verified = verified; }
    public boolean isMonthlyFeePaid() { return monthlyFeePaid; }
    public void setMonthlyFeePaid(boolean monthlyFeePaid) { this.monthlyFeePaid = monthlyFeePaid; }
    public LocalDate getFeePaidUntil() { return feePaidUntil; }
    public void setFeePaidUntil(LocalDate feePaidUntil) { this.feePaidUntil = feePaidUntil; }
    public long getTokenBalance() { return tokenBalance; }
    public void setTokenBalance(long tokenBalance) { this.tokenBalance = tokenBalance; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
