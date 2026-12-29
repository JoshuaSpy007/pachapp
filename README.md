# PACHAPP — Household Module

Full-stack **Household Module** built with **Flutter** (`mobile/`) and **Spring Boot 3 + Java 21** (`backend/`).

Zero hardcoded or dummy data: every screen loads live data from the REST API, persists to a real relational database (**persistent H2** locally out-of-the-box, or **PostgreSQL** via Docker Compose), and exposes documented inter-module integration APIs so teammates' **Worker**, **Admin/Local Body**, **Partner Store/KSEB**, and **AI Plastic Detection** modules can plug right in.

---

## Project Structure

- `backend/` — Spring Boot 3.3.5 (Java 21), Flyway migrations, Spring Security + JWT + BCrypt, API-key protected `/api/v1/integration/**` endpoints, Swagger/OpenAPI, auto-refund voucher expiry scheduler.
- `mobile/` — Flutter Material 3 app matching all 6 PachApp screens with English & Malayalam (`EN` / `മലയാളം`) switching, QR code generation & sharing, and custom 3-month plastic usage chart.
- `INTEGRATION_GUIDE.md` — Contract docs for connecting friends' modules.
- `docs/integration-examples.http` — Ready-to-run HTTP examples.
- `docker-compose.yml` — PostgreSQL + Spring Boot container setup.

---

## Running Locally

### 1. Start the Spring Boot Backend
Requires **Java 21**. Uses persistent file-based H2 (`./backend/data/pachapp_db`) by default — no database installation needed.

With Maven installed (or using the Maven wrapper once fetched):
```bash
cd backend
mvn spring-boot:run
```
Swagger UI: `http://localhost:8080/swagger-ui.html`
H2 Console: `http://localhost:8080/h2-console`

Optional: To bootstrap initial Ward + KSEB/Supplyco/Ration Shop catalog rows (no fake users or pickups), run `backend/src/main/resources/db/optional/reference_setup.sql` or send requests from `docs/integration-examples.http`.

### 2. Run with PostgreSQL (Production / Team Sharing)
```bash
docker compose up --build
```

### 3. Run the Flutter App
```bash
cd mobile
flutter pub get
flutter run
```
On the Login screen, tap the **Server URL** icon (top right) to point the app to:
- Android emulator: `http://10.0.2.2:8080` (default on Android)
- Web / Windows / iOS Simulator: `http://localhost:8080`
- Real phone on same Wi-Fi: `http://<your-computer-lan-ip>:8080`

Register a new household account to get your unique **House QR Code** (`PACH-HH-XXXXXXXX`) immediately!
