package com.pachapp.household;

import com.pachapp.household.repository.EmailVerificationTokenRepository;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDate;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class HouseholdFlowIntegrationTest {

    private static final String API_KEY = "pachapp-dev-integration-key-change-me";

    @Autowired
    MockMvc mvc;

    @Autowired
    ObjectMapper mapper;

    @Autowired
    EmailVerificationTokenRepository verificationTokenRepo;

    @Test
    void fullHouseholdAndInterModuleFlow() throws Exception {
        // 1. Admin creates ward, worker, partner
        mvc.perform(post("/api/v1/integration/wards")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"code":"MEP-W04","name":"Ward 4","localBodyName":"Meppadi Grama Panchayat","district":"Wayanad","plasticLimit3mKg":4.0,"monthlyFeeAmount":50.0}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value("MEP-W04"));

        mvc.perform(post("/api/v1/integration/workers")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"workerCode":"GA-MEP-014","displayName":"Sujatha K.","wardCode":"MEP-W04"}
                                """))
                .andExpect(status().isOk());

        mvc.perform(post("/api/v1/integration/partners")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"code":"SUPPLYCO","name":"Supplyco Outlet","subtitle":"Get voucher QR at checkout","minTokens":500,"maxTokens":5000,"voucherValidityDays":7}
                                """))
                .andExpect(status().isOk());

        // 2. Household registers with email -> requires email verification
        String regResp = mvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"fullName":"Akshaya","email":"akshaya@test.local","password":"password123","houseNumber":"4/128","locality":"Poothakolly","wardCode":"MEP-W04"}
                                """))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.requiresEmailVerification").value(true))
                .andReturn().getResponse().getContentAsString();
        JsonNode regNode = mapper.readTree(regResp);
        long userId = regNode.get("userId").asLong();
        String pendingToken = regNode.get("pendingToken").asText();
        String qrCode = regNode.get("houseQrCode").asText();
        assertThat(qrCode).startsWith("PACH-HH-");

        // Pending token must NOT access household dashboard before email is verified
        mvc.perform(get("/api/v1/household/me/dashboard")
                        .header("Authorization", "Bearer " + pendingToken))
                .andExpect(status().isForbidden());

        // Polling status before clicking link returns false
        mvc.perform(get("/api/v1/auth/verification-status")
                        .header("Authorization", "Bearer " + pendingToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.emailVerified").value(false));

        // Click real verification link from email
        String emailToken = verificationTokenRepo
                .findByUserIdAndUsedAtIsNullOrderByCreatedAtDesc(userId)
                .get(0).getToken();
        mvc.perform(get("/api/v1/auth/verify-email").param("token", emailToken))
                .andExpect(status().isOk())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("Email Verified!")));

        // Polling status now returns true and promotes to full ROLE_HOUSEHOLD JWT
        String statusResp = mvc.perform(get("/api/v1/auth/verification-status")
                        .header("Authorization", "Bearer " + pendingToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.emailVerified").value(true))
                .andReturn().getResponse().getContentAsString();
        String jwt = mapper.readTree(statusResp).get("auth").get("token").asText();
        assertThat(jwt).isNotBlank();

        // 3. Admin verifies household & assigns worker
        mvc.perform(put("/api/v1/integration/households/" + qrCode + "/status")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"verified":true,"monthlyFeePaid":true,"assignedWorkerCode":"GA-MEP-014"}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.verified").value(true));

        // 4. Worker schedules pickup
        LocalDate nextDate = LocalDate.now().plusDays(2);
        String schedResp = mvc.perform(post("/api/v1/integration/worker/schedules")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"houseQrCode":"%s","workerCode":"GA-MEP-014","scheduledDate":"%s","timeSlot":"9:00 AM - 1:00 PM"}
                                """.formatted(qrCode, nextDate)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        long scheduleId = mapper.readTree(schedResp).get("scheduleId").asLong();

        // 5. Household confirms availability
        mvc.perform(post("/api/v1/household/me/pickups/" + scheduleId + "/confirm-availability")
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.availabilityStatus").value("AVAILABLE"));

        // 6. Worker submits pickup exceeding ward plastic limit (5.4 kg > 4.0 kg)
        String pickupResp = mvc.perform(post("/api/v1/integration/worker/pickups")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"houseQrCode":"%s","workerCode":"GA-MEP-014","scheduleId":%d,"weightKg":12.0,"plasticWeightKg":5.4,"tokensAwarded":1500,"verificationSource":"SCALE_PHOTO","externalRefId":"EXT-001"}
                                """.formatted(qrCode, scheduleId)))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        long pickupId = mapper.readTree(pickupResp).get("id").asLong();

        // 7. Admin approves pickup -> credits 1500 tokens
        mvc.perform(post("/api/v1/integration/pickups/" + pickupId + "/review")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"status":"APPROVED","reviewedBy":"ward-admin"}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("APPROVED"));

        // 8. Household dashboard reflects alert + 1500 tokens
        mvc.perform(get("/api/v1/household/me/dashboard")
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.tokenBalance").value(1500))
                .andExpect(jsonPath("$.plasticAlert.aboveLimit").value(true));

        // 9. Household redeems 1000 tokens voucher -> balance becomes 500
        String voucherResp = mvc.perform(post("/api/v1/household/me/vouchers/redeem")
                        .header("Authorization", "Bearer " + jwt)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"partnerCode":"SUPPLYCO","tokensToSpend":1000}
                                """))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.discountInr").value(100.00))
                .andReturn().getResponse().getContentAsString();
        String backupCode = mapper.readTree(voucherResp).get("backupCode").asText();

        // 10. Partner verifies & redeems voucher
        mvc.perform(post("/api/v1/integration/partner/vouchers/verify")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"backupCode":"%s"}
                                """.formatted(backupCode)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.valid").value(true));

        mvc.perform(post("/api/v1/integration/partner/vouchers/redeem")
                        .header("X-API-Key", API_KEY)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {"backupCode":"%s","partnerRef":"SUP-BILL-901"}
                                """.formatted(backupCode)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("REDEEMED"));
    }
}
