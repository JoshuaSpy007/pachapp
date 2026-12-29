package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "vouchers")
public class Voucher {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "household_id", nullable = false)
    private Household household;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "partner_id", nullable = false)
    private RewardPartner partner;

    @Column(name = "voucher_code", nullable = false, unique = true, length = 120)
    private String voucherCode;

    @Column(name = "backup_code", nullable = false, unique = true, length = 12)
    private String backupCode;

    @Column(name = "tokens_spent", nullable = false)
    private long tokensSpent;

    @Column(name = "discount_inr", nullable = false, precision = 10, scale = 2)
    private BigDecimal discountInr;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private VoucherStatus status = VoucherStatus.ACTIVE;

    @Column(name = "expires_at", nullable = false)
    private Instant expiresAt;

    @Column(name = "redeemed_at")
    private Instant redeemedAt;

    @Column(name = "redeemed_by_partner_ref", length = 150)
    private String redeemedByPartnerRef;

    @Column(name = "refunded_at")
    private Instant refundedAt;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public Household getHousehold() { return household; }
    public void setHousehold(Household household) { this.household = household; }
    public RewardPartner getPartner() { return partner; }
    public void setPartner(RewardPartner partner) { this.partner = partner; }
    public String getVoucherCode() { return voucherCode; }
    public void setVoucherCode(String voucherCode) { this.voucherCode = voucherCode; }
    public String getBackupCode() { return backupCode; }
    public void setBackupCode(String backupCode) { this.backupCode = backupCode; }
    public long getTokensSpent() { return tokensSpent; }
    public void setTokensSpent(long tokensSpent) { this.tokensSpent = tokensSpent; }
    public BigDecimal getDiscountInr() { return discountInr; }
    public void setDiscountInr(BigDecimal discountInr) { this.discountInr = discountInr; }
    public VoucherStatus getStatus() { return status; }
    public void setStatus(VoucherStatus status) { this.status = status; }
    public Instant getExpiresAt() { return expiresAt; }
    public void setExpiresAt(Instant expiresAt) { this.expiresAt = expiresAt; }
    public Instant getRedeemedAt() { return redeemedAt; }
    public void setRedeemedAt(Instant redeemedAt) { this.redeemedAt = redeemedAt; }
    public String getRedeemedByPartnerRef() { return redeemedByPartnerRef; }
    public void setRedeemedByPartnerRef(String redeemedByPartnerRef) { this.redeemedByPartnerRef = redeemedByPartnerRef; }
    public Instant getRefundedAt() { return refundedAt; }
    public void setRefundedAt(Instant refundedAt) { this.refundedAt = refundedAt; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
