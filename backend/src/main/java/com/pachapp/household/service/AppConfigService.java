package com.pachapp.household.service;

import com.pachapp.household.entity.AppConfig;
import com.pachapp.household.repository.AppConfigRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.Arrays;
import java.util.List;

@Service
public class AppConfigService {

    private final AppConfigRepository repo;

    public AppConfigService(AppConfigRepository repo) {
        this.repo = repo;
    }

    public String getString(String key, String fallback) {
        return repo.findById(key).map(AppConfig::getConfigValue).orElse(fallback);
    }

    public int getInt(String key, int fallback) {
        try {
            return Integer.parseInt(getString(key, String.valueOf(fallback)).trim());
        } catch (NumberFormatException ex) {
            return fallback;
        }
    }

    public long getLong(String key, long fallback) {
        try {
            return Long.parseLong(getString(key, String.valueOf(fallback)).trim());
        } catch (NumberFormatException ex) {
            return fallback;
        }
    }

    public int getTokensPerRupee() {
        return Math.max(1, getInt("tokens_per_rupee", 10));
    }

    public long getMinRedeemTokens() {
        return Math.max(1, getLong("min_redeem_tokens", 500));
    }

    public int getDefaultVoucherValidityDays() {
        return Math.max(1, getInt("default_voucher_validity_days", 7));
    }

    public long getDefaultVoucherTokens() {
        return Math.max(getMinRedeemTokens(), getLong("default_voucher_tokens", 1000));
    }

    public List<String> getAvailableTimeSlots() {
        String raw = getString("available_time_slots", "9:00 AM - 1:00 PM|2:00 PM - 5:00 PM");
        return Arrays.stream(raw.split("\\|"))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .toList();
    }

    public List<Integer> getRescheduleDayOffsets() {
        String raw = getString("reschedule_days_ahead", "3,7,10");
        return Arrays.stream(raw.split(","))
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .map(Integer::parseInt)
                .toList();
    }

    public BigDecimal tokensToRupees(long tokens) {
        return BigDecimal.valueOf(tokens)
                .divide(BigDecimal.valueOf(getTokensPerRupee()), 2, RoundingMode.HALF_UP);
    }

    @Transactional
    public AppConfig upsert(String key, String value, String description) {
        AppConfig cfg = repo.findById(key).orElseGet(() -> new AppConfig(key, value, description));
        cfg.setConfigValue(value);
        if (description != null) {
            cfg.setDescription(description);
        }
        cfg.setUpdatedAt(Instant.now());
        return repo.save(cfg);
    }
}
