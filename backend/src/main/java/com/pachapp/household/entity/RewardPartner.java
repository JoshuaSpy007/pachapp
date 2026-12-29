package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "reward_partners")
public class RewardPartner {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 60)
    private String code;

    @Column(nullable = false, length = 150)
    private String name;

    @Column(name = "name_ml", length = 200)
    private String nameMl;

    @Column(nullable = false, length = 200)
    private String subtitle;

    @Column(name = "subtitle_ml", length = 250)
    private String subtitleMl;

    @Column(name = "icon_key", nullable = false, length = 40)
    private String iconKey = "store";

    @Column(nullable = false, length = 50)
    private String category = "RETAIL";

    @Column(name = "min_tokens", nullable = false)
    private long minTokens = 500L;

    @Column(name = "max_tokens", nullable = false)
    private long maxTokens = 10000L;

    @Column(name = "voucher_validity_days", nullable = false)
    private int voucherValidityDays = 7;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "display_order", nullable = false)
    private int displayOrder = 0;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getNameMl() { return nameMl; }
    public void setNameMl(String nameMl) { this.nameMl = nameMl; }
    public String getSubtitle() { return subtitle; }
    public void setSubtitle(String subtitle) { this.subtitle = subtitle; }
    public String getSubtitleMl() { return subtitleMl; }
    public void setSubtitleMl(String subtitleMl) { this.subtitleMl = subtitleMl; }
    public String getIconKey() { return iconKey; }
    public void setIconKey(String iconKey) { this.iconKey = iconKey; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public long getMinTokens() { return minTokens; }
    public void setMinTokens(long minTokens) { this.minTokens = minTokens; }
    public long getMaxTokens() { return maxTokens; }
    public void setMaxTokens(long maxTokens) { this.maxTokens = maxTokens; }
    public int getVoucherValidityDays() { return voucherValidityDays; }
    public void setVoucherValidityDays(int voucherValidityDays) { this.voucherValidityDays = voucherValidityDays; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
    public int getDisplayOrder() { return displayOrder; }
    public void setDisplayOrder(int displayOrder) { this.displayOrder = displayOrder; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
