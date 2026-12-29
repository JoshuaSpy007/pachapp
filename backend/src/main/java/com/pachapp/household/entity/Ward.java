package com.pachapp.household.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "wards")
public class Ward {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 50)
    private String code;

    @Column(nullable = false, length = 120)
    private String name;

    @Column(name = "local_body_name", nullable = false, length = 150)
    private String localBodyName;

    @Column(nullable = false, length = 100)
    private String district;

    @Column(name = "plastic_limit_3m_kg", nullable = false, precision = 10, scale = 2)
    private BigDecimal plasticLimit3mKg = new BigDecimal("4.00");

    @Column(name = "monthly_fee_amount", nullable = false, precision = 10, scale = 2)
    private BigDecimal monthlyFeeAmount = new BigDecimal("50.00");

    @Column(name = "support_phone", length = 40)
    private String supportPhone;

    @Column(name = "support_email", length = 150)
    private String supportEmail;

    @Column(name = "office_hours", length = 120)
    private String officeHours;

    @Column(name = "office_address", length = 300)
    private String officeAddress;

    @Column(nullable = false)
    private boolean active = true;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getLocalBodyName() { return localBodyName; }
    public void setLocalBodyName(String localBodyName) { this.localBodyName = localBodyName; }
    public String getDistrict() { return district; }
    public void setDistrict(String district) { this.district = district; }
    public BigDecimal getPlasticLimit3mKg() { return plasticLimit3mKg; }
    public void setPlasticLimit3mKg(BigDecimal plasticLimit3mKg) { this.plasticLimit3mKg = plasticLimit3mKg; }
    public BigDecimal getMonthlyFeeAmount() { return monthlyFeeAmount; }
    public void setMonthlyFeeAmount(BigDecimal monthlyFeeAmount) { this.monthlyFeeAmount = monthlyFeeAmount; }
    public String getSupportPhone() { return supportPhone; }
    public void setSupportPhone(String supportPhone) { this.supportPhone = supportPhone; }
    public String getSupportEmail() { return supportEmail; }
    public void setSupportEmail(String supportEmail) { this.supportEmail = supportEmail; }
    public String getOfficeHours() { return officeHours; }
    public void setOfficeHours(String officeHours) { this.officeHours = officeHours; }
    public String getOfficeAddress() { return officeAddress; }
    public void setOfficeAddress(String officeAddress) { this.officeAddress = officeAddress; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
