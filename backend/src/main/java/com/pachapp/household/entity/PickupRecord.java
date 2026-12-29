package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(name = "pickup_records")
public class PickupRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "household_id", nullable = false)
    private Household household;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "worker_id")
    private Worker worker;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "schedule_id")
    private PickupSchedule schedule;

    @Column(name = "pickup_date", nullable = false)
    private LocalDate pickupDate;

    @Column(name = "summary_text", nullable = false, length = 255)
    private String summaryText;

    @Column(name = "weight_kg", nullable = false, precision = 10, scale = 2)
    private BigDecimal weightKg = BigDecimal.ZERO;

    @Column(name = "plastic_weight_kg", nullable = false, precision = 10, scale = 2)
    private BigDecimal plasticWeightKg = BigDecimal.ZERO;

    @Column(name = "bottle_count", nullable = false)
    private int bottleCount = 0;

    @Column(name = "cover_count", nullable = false)
    private int coverCount = 0;

    @Enumerated(EnumType.STRING)
    @Column(name = "verification_source", nullable = false, length = 40)
    private VerificationSource verificationSource = VerificationSource.MANUAL_COUNT;

    @Column(name = "photo_url", length = 500)
    private String photoUrl;

    @Column(name = "worker_bonus_tokens", nullable = false)
    private long workerBonusTokens = 0L;

    @Column(name = "sack_type", length = 40)
    private String sackType;

    @Column(name = "scale_photo_url", length = 500)
    private String scalePhotoUrl;

    @Column(name = "ai_estimated_kg", precision = 10, scale = 2)
    private BigDecimal aiEstimatedKg;

    @Column(name = "tokens_awarded", nullable = false)
    private long tokensAwarded = 0L;

    @Column(name = "tokens_credited", nullable = false)
    private boolean tokensCredited = false;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private PickupStatus status = PickupStatus.PENDING_REVIEW;

    @Column(name = "reviewed_by", length = 120)
    private String reviewedBy;

    @Column(name = "reviewed_at")
    private Instant reviewedAt;

    @Column(name = "review_note", length = 400)
    private String reviewNote;

    @Column(name = "external_ref_id", unique = true, length = 120)
    private String externalRefId;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Household getHousehold() { return household; }
    public void setHousehold(Household household) { this.household = household; }
    public Worker getWorker() { return worker; }
    public void setWorker(Worker worker) { this.worker = worker; }
    public PickupSchedule getSchedule() { return schedule; }
    public void setSchedule(PickupSchedule schedule) { this.schedule = schedule; }
    public LocalDate getPickupDate() { return pickupDate; }
    public void setPickupDate(LocalDate pickupDate) { this.pickupDate = pickupDate; }
    public String getSummaryText() { return summaryText; }
    public void setSummaryText(String summaryText) { this.summaryText = summaryText; }
    public BigDecimal getWeightKg() { return weightKg; }
    public void setWeightKg(BigDecimal weightKg) { this.weightKg = weightKg; }
    public BigDecimal getPlasticWeightKg() { return plasticWeightKg; }
    public void setPlasticWeightKg(BigDecimal plasticWeightKg) { this.plasticWeightKg = plasticWeightKg; }
    public int getBottleCount() { return bottleCount; }
    public void setBottleCount(int bottleCount) { this.bottleCount = bottleCount; }
    public int getCoverCount() { return coverCount; }
    public void setCoverCount(int coverCount) { this.coverCount = coverCount; }
    public VerificationSource getVerificationSource() { return verificationSource; }
    public void setVerificationSource(VerificationSource verificationSource) { this.verificationSource = verificationSource; }
    public String getPhotoUrl() { return photoUrl; }
    public void setPhotoUrl(String photoUrl) { this.photoUrl = photoUrl; }
    public long getTokensAwarded() { return tokensAwarded; }
    public void setTokensAwarded(long tokensAwarded) { this.tokensAwarded = tokensAwarded; }
    public boolean isTokensCredited() { return tokensCredited; }
    public void setTokensCredited(boolean tokensCredited) { this.tokensCredited = tokensCredited; }
    public PickupStatus getStatus() { return status; }
    public void setStatus(PickupStatus status) { this.status = status; }
    public String getReviewedBy() { return reviewedBy; }
    public void setReviewedBy(String reviewedBy) { this.reviewedBy = reviewedBy; }
    public Instant getReviewedAt() { return reviewedAt; }
    public void setReviewedAt(Instant reviewedAt) { this.reviewedAt = reviewedAt; }
    public String getReviewNote() { return reviewNote; }
    public void setReviewNote(String reviewNote) { this.reviewNote = reviewNote; }
    public String getExternalRefId() { return externalRefId; }
    public void setExternalRefId(String externalRefId) { this.externalRefId = externalRefId; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
    public long getWorkerBonusTokens() { return workerBonusTokens; }
    public void setWorkerBonusTokens(long workerBonusTokens) { this.workerBonusTokens = workerBonusTokens; }
    public String getSackType() { return sackType; }
    public void setSackType(String sackType) { this.sackType = sackType; }
    public String getScalePhotoUrl() { return scalePhotoUrl; }
    public void setScalePhotoUrl(String scalePhotoUrl) { this.scalePhotoUrl = scalePhotoUrl; }
    public BigDecimal getAiEstimatedKg() { return aiEstimatedKg; }
    public void setAiEstimatedKg(BigDecimal aiEstimatedKg) { this.aiEstimatedKg = aiEstimatedKg; }
}
