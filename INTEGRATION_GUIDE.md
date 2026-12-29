# PachApp — Inter-Module Integration Guide

This guide explains how your teammates' modules connect to the **Household Module Backend** (`http://<server-ip>:8080`).

Interactive OpenAPI / Swagger UI is available at:
- **`http://localhost:8080/swagger-ui.html`**
- OpenAPI JSON schema: **`http://localhost:8080/v3/api-docs`**

---

## Authentication for External Modules

All `/api/v1/integration/**` endpoints accept either:
1. **`X-API-Key: <PACHAPP_INTEGRATION_API_KEY>`** header (default local dev key: `pachapp-dev-integration-key-change-me`), **OR**
2. A Bearer JWT with role `ADMIN`, `WORKER`, or `PARTNER`.

> Change `PACHAPP_INTEGRATION_API_KEY` and `PACHAPP_JWT_SECRET` via environment variables before deploying!

---

## Module Contracts

### 1. Admin / Local Body Module
| Action | Method & Path |
|---|---|
| Create/update Ward, plastic limit, monthly fee, support contact | `POST /api/v1/integration/wards` |
| Create/update Waste Worker | `POST /api/v1/integration/workers` |
| Create/update Reward Partner (KSEB, Supplyco, Ration Shop) | `POST /api/v1/integration/partners` |
| Update global config (`tokens_per_rupee`, `min_redeem_tokens`, etc.) | `PUT /api/v1/integration/config/{key}` |
| Verify household / update fee status / assign worker | `PUT /api/v1/integration/households/{houseQrOrId}/status` |
| Approve or reject pickup (credits tokens atomically on `APPROVED`) | `POST /api/v1/integration/pickups/{pickupId}/review` |
| Send bilingual notification (EN + ML) | `POST /api/v1/integration/notifications` |
| List / resolve household support tickets | `GET /api/v1/integration/support/tickets` / `PATCH /api/v1/integration/support/tickets/{id}` |

### 2. Waste Worker / Collector Module
| Action | Method & Path |
|---|---|
| Scan House QR Code (`PACH-HH-XXXXXXXX`) to fetch household | `GET /api/v1/integration/worker/households/{houseQrCode}` |
| Fetch worker's upcoming pickups with household availability & notes | `GET /api/v1/integration/worker/{workerCode}/schedules` |
| Schedule next waste pickup for a household | `POST /api/v1/integration/worker/schedules` |
| Submit completed pickup (`externalRefId` prevents duplicate submissions) | `POST /api/v1/integration/worker/pickups` |

### 3. AI Plastic Detection / Scale Vision Module
| Action | Method & Path |
|---|---|
| Attach AI-detected plastic weight, bottle/cover counts, photo URL & suggested tokens | `POST /api/v1/integration/ai/pickups/{pickupId}/analysis` |

### 4. Partner Store / KSEB / Ration Shop Module
| Action | Method & Path |
|---|---|
| Verify a household voucher by QR payload (`voucherCode`) or 6-digit `backupCode` | `POST /api/v1/integration/partner/vouchers/verify` |
| Mark voucher as `REDEEMED` with bill reference (`partnerRef`) | `POST /api/v1/integration/partner/vouchers/redeem` |

---

## Automatic Background Behavior

- **Unused Voucher Auto-Refund**: `VoucherExpiryScheduler` runs periodically (default every 15 min, configurable via `PACHAPP_VOUCHER_EXPIRY_CRON`), marks expired `ACTIVE` vouchers as `EXPIRED`, atomically refunds the tokens to the household wallet, logs a `REFUND` transaction, and sends a bilingual notification.
- **3-Month Plastic Usage Alert**: Dynamically calculated from non-rejected `pickup_records` in the last 3 calendar months against `ward.plastic_limit_3m_kg`.
- **Idempotency**: Supply `externalRefId` on worker schedules and pickups so network retries never duplicate records or double-credit tokens.
