package com.pachapp.household.service;

import com.pachapp.household.entity.*;
import com.pachapp.household.repository.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

/**
 * Idempotently seeds initial admin portal accounts (Super Admin, 14 District Admins,
 * and Meppadi IT Officer + Local Body) only if they do not already exist.
 * Does NOT insert any fake households, pickups, or workers.
 */
@Component
public class PortalBootstrapSeeder implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(PortalBootstrapSeeder.class);

    private final UserRepository userRepo;
    private final PortalProfileRepository profileRepo;
    private final LocalBodyRepository localBodyRepo;
    private final PasswordEncoder passwordEncoder;

    public PortalBootstrapSeeder(UserRepository userRepo,
                                 PortalProfileRepository profileRepo,
                                 LocalBodyRepository localBodyRepo,
                                 PasswordEncoder passwordEncoder) {
        this.userRepo = userRepo;
        this.profileRepo = profileRepo;
        this.localBodyRepo = localBodyRepo;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        // Super Admin
        seedPortalUser("superadmin", "Kerala@2026", Role.SUPER_ADMIN,
                "Kerala State Super Admin", "All 14 Districts", null, null);

        // 14 Kerala District Admins
        List<SeedAdmin> districtAdmins = List.of(
                new SeedAdmin("admin.tvm", "Tvm@123", "Thiruvananthapuram Admin", "Thiruvananthapuram"),
                new SeedAdmin("admin.kollam", "Kollam@123", "Kollam Admin", "Kollam"),
                new SeedAdmin("admin.pta", "Pta@123", "Pathanamthitta Admin", "Pathanamthitta"),
                new SeedAdmin("admin.alappuzha", "Alpy@123", "Alappuzha Admin", "Alappuzha"),
                new SeedAdmin("admin.kottayam", "Ktm@123", "Kottayam Admin", "Kottayam"),
                new SeedAdmin("admin.idukki", "Idk@123", "Idukki Admin", "Idukki"),
                new SeedAdmin("admin.ernakulam", "Ekm@123", "Ernakulam Admin", "Ernakulam"),
                new SeedAdmin("admin.thrissur", "Tsr@123", "Thrissur Admin", "Thrissur"),
                new SeedAdmin("admin.palakkad", "Pkd@123", "Palakkad Admin", "Palakkad"),
                new SeedAdmin("admin.malappuram", "Mlp@123", "Malappuram Admin", "Malappuram"),
                new SeedAdmin("admin.kozhikode", "Kkd@123", "Kozhikode Admin", "Kozhikode"),
                new SeedAdmin("admin.wayanad", "Wyd@123", "Wayanad Admin", "Wayanad"),
                new SeedAdmin("admin.kannur", "Knr@123", "Kannur Admin", "Kannur"),
                new SeedAdmin("admin.kasaragod", "Ksd@123", "Kasaragod Admin", "Kasaragod")
        );

        for (SeedAdmin da : districtAdmins) {
            seedPortalUser(da.username(), da.password(), Role.DISTRICT_ADMIN,
                    da.name(), da.district(), da.district(), null);
        }

        // Default Meppadi Local Body + IT Officer
        LocalBody meppadi = localBodyRepo.findByCodeIgnoreCase("meppadi_gp").orElseGet(() -> {
            LocalBody lb = new LocalBody();
            lb.setCode("meppadi_gp");
            lb.setName("Meppadi Grama Panchayat");
            lb.setType("GRAMA_PANCHAYAT");
            lb.setDistrict("Wayanad");
            lb.setStatus("ACTIVE");
            lb.setCreatedAt(Instant.now());
            lb.setUpdatedAt(Instant.now());
            return localBodyRepo.save(lb);
        });

        User meppadiOfficer = seedPortalUser("it.meppadi", "Meppadi@123", Role.IT_PRO,
                "Meppadi IT Officer", "Meppadi Grama Panchayat", "Wayanad", meppadi);

        if (meppadi.getOfficerUser() == null && meppadiOfficer != null) {
            meppadi.setOfficerUser(meppadiOfficer);
            meppadi.setUpdatedAt(Instant.now());
            localBodyRepo.save(meppadi);
        }

        log.info("Portal accounts verified/seeded.");
    }

    private User seedPortalUser(String username,
                                String rawPassword,
                                Role role,
                                String fullName,
                                String scopeLabel,
                                String district,
                                LocalBody localBody) {
        var existingProfile = profileRepo.findByUsernameIgnoreCase(username);
        if (existingProfile.isPresent()) {
            return existingProfile.get().getUser();
        }

        String syntheticEmail = username.toLowerCase() + "@portal.pachapp.local";
        User user = userRepo.findByEmailIgnoreCase(syntheticEmail).orElseGet(() -> {
            User u = new User();
            u.setEmail(syntheticEmail);
            u.setFullName(fullName);
            u.setPasswordHash(passwordEncoder.encode(rawPassword));
            u.setRole(role);
            u.setPreferredLanguage("en");
            u.setActive(true);
            u.setEmailVerified(true);
            u.setEmailVerifiedAt(Instant.now());
            u.setCreatedAt(Instant.now());
            u.setUpdatedAt(Instant.now());
            return userRepo.save(u);
        });

        PortalProfile profile = new PortalProfile();
        profile.setUser(user);
        profile.setUsername(username.toLowerCase());
        profile.setPortalRole(role);
        profile.setScopeLabel(scopeLabel);
        profile.setDistrict(district);
        profile.setLocalBody(localBody);
        profile.setStatus("ACTIVE");
        profile.setCreatedAt(Instant.now());
        profile.setUpdatedAt(Instant.now());
        profileRepo.save(profile);
        return user;
    }

    private record SeedAdmin(String username, String password, String name, String district) {}
}
