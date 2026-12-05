# SafeRoute – AI-Powered Women's Safety & Emergency Navigation

> *"Navigate with confidence. Reach help when it matters."*

SafeRoute is a Flutter + Python FastAPI navigation application designed for women's personal safety. It evaluates pedestrian walking routes using transparent, rule-based safety factors alongside distance and travel time, provides consent-gated Emergency SOS tools, displays community safety reports, and locates nearby OpenStreetMap police stations and hospitals.

---

## Project Architecture (Stages 1–9 + Isolated PoC)

```text
SafeRoute/
├── backend/                               # Python FastAPI Backend
│   ├── app/
│   │   ├── __init__.py
│   │   ├── main.py                        # FastAPI entrypoint, CORS, & app.main:app runner
│   │   ├── core/
│   │   │   └── config.py                  # Environment settings & defaults (.env)
│   │   ├── api/v1/
│   │   │   ├── __init__.py                # Registers health, safety, sos, reports, help-points routers
│   │   │   └── endpoints/
│   │   │       ├── health.py              # GET /api/v1/health/
│   │   │       ├── safety.py              # POST /score-route, /compare-routes, GET /methodology, /status
│   │   │       ├── sos.py                 # GET /status, POST /trigger, /cancel, /stop, /handoff
│   │   │       ├── reports.py             # POST /reports, GET /reports/nearby, PATCH /{id}/status
│   │   │       └── help_points.py         # GET /help-points/nearby
│   │   ├── schemas/
│   │   │   ├── safety_score.py            # Safety scoring & route comparison schemas
│   │   │   ├── sos.py                     # Emergency SOS request/response models
│   │   │   ├── community_report.py        # Community report & moderation schemas
│   │   │   └── help_point.py              # Nearby help points response models
│   │   └── services/
│   │       ├── safety_scoring.py          # 5-factor rule-based route safety & comparison engine
│   │       ├── sos_service.py             # In-memory SOS session state, consent & Maps link builder
│   │       ├── community_reports_service.py # In-memory reports store, duplicate/stale/PII rules
│   │       └── help_points_service.py     # Overpass API + mirror + Nominatim fallback query engine
│   ├── tests/
│   │   ├── test_safety_scoring.py         # Stage 6–7 safety scoring & comparison tests (10 tests)
│   │   ├── test_sos.py                    # Stage 8 Emergency SOS tests (6 tests)
│   │   └── test_reports_and_help.py       # Stage 9 reports & nearby help points tests (7 tests)
│   ├── requirements.txt                   # fastapi, uvicorn, pydantic, python-dotenv, httpx, pytest
│   ├── .env.example                       # Safe sample environment variables template
│   └── .env                               # Active local environment configuration
│
├── frontend/                              # Flutter Mobile & Cross-Platform App
│   ├── lib/
│   │   ├── main.dart                      # App entrypoint & SafeRoute Material theme
│   │   ├── theme/
│   │   │   └── app_theme.dart             # Primary Navy, Secondary Navy, Accent Teal, SOS Red palette
│   │   ├── screens/
│   │   │   ├── welcome_screen.dart        # Hero landing screen & guest entry
│   │   │   ├── auth/
│   │   │   │   ├── login_screen.dart      # Demo-only client validation sign-in screen
│   │   │   │   └── register_screen.dart   # Demo-only client validation sign-up screen
│   │   │   ├── main_navigation.dart       # Bottom navigation shell (Home, Map, SOS, Profile)
│   │   │   ├── home_screen.dart           # Greeting, backend health pill, quick SOS & shortcuts
│   │   │   ├── map_screen.dart            # OSM map, GPS, search, multi-routes, reports & help points
│   │   │   ├── sos_screen.dart            # Consent-confirmed SOS trigger, contacts & hotlines
│   │   │   ├── profile_screen.dart        # Trusted contacts, safety toggles & Experimental Labs PoC
│   │   │   └── satellite_poc_screen.dart  # Isolated MapLibre satellite PoC (not in production map)
│   │   ├── services/
│   │   │   ├── api_service.dart           # Backend baseUrl resolver & health check
│   │   │   ├── location_service.dart      # Geolocator permission & single-shot GPS acquisition
│   │   │   ├── geocoding_service.dart     # OpenStreetMap Nominatim search & debouncing
│   │   │   ├── routing_service.dart       # OSRM Foot walking routes & alternative routes
│   │   │   ├── safety_service.dart        # Backend safety scoring/comparison + offline fallback
│   │   │   ├── sos_service.dart           # SOS consent orchestration & native SMS/Share/Dial handoff
│   │   │   ├── emergency_contacts_service.dart # Persistent local trusted contacts store
│   │   │   ├── community_reports_service.dart  # Report submission, nearby lookup & offline demo fallback
│   │   │   ├── help_points_service.dart   # Nearby police/hospital lookup & directions launcher
│   │   │   └── satellite_poc_service.dart # Isolated OpenAerialMap/Esri/OpenFreeMap MapLibre PoC helper
│   │   └── widgets/
│   │       ├── add_trusted_contact_dialog.dart
│   │       ├── report_hazard_dialog.dart
│   │       └── stage9_map_sheets.dart
│   ├── android/app/src/main/kotlin/com/saferoute/saferoute_app/MainActivity.kt
│   ├── pubspec.yaml                       # http, flutter_map, latlong2, geolocator, path_provider, maplibre_gl
│   └── test/
│       ├── widget_test.dart               # Stage 4–9 unit & widget tests (26 tests)
│       └── satellite_poc_test.dart        # Isolated MapLibre satellite PoC tests (14 tests)
│
└── README.md
```

---

## Brand Color Palette

- **Primary Navy:** `#0D1B2A`
- **Secondary Navy:** `#1B263B`
- **Accent Teal:** `#00A896` / `#028090`
- **Emergency SOS Red:** `#E63946`
- **Surface / Background:** `#FFFFFF` / `#F8F9FA`

---

## Fresh Installation & Run Instructions

### Prerequisites
- Python 3.11+ (tested with Python 3.14)
- Flutter SDK 3.44+ (tested with Flutter 3.50.1 / Dart 3.14.0)
- Android Studio / Android SDK + Android Emulator (or a connected Android device)

### 1. Backend Setup (FastAPI)

From `D:\Asvanth\SafeRoute\backend`:

```powershell
cd D:\Asvanth\SafeRoute\backend

# Create and activate a Python virtual environment (skip creation if venv/ already exists)
python -m venv venv
.\venv\Scripts\Activate.ps1

# Install backend dependencies
pip install -r requirements.txt

# Create local .env from the safe example template (skip if .env already exists)
Copy-Item .env.example .env
```

Start the FastAPI backend using the supported `uvicorn` command:

```powershell
cd D:\Asvanth\SafeRoute\backend
.\venv\Scripts\python.exe -m uvicorn app.main:app --host 0.0.0.0 --port 8000
```

*(Or, with the virtual environment activated: `uvicorn app.main:app --host 0.0.0.0 --port 8000`. Note: `--reload` can also be appended during development. `python -m app.main` is also supported from `backend/`.)*

- Interactive Swagger API Docs: `http://localhost:8000/api/v1/docs`
- Health Status Endpoint: `http://localhost:8000/api/v1/health/`

### 2. Frontend Setup & Run (Flutter)

From `D:\Asvanth\SafeRoute\frontend`:

```powershell
cd D:\Asvanth\SafeRoute\frontend
flutter pub get
flutter run -d emulator-5554
```

#### Backend URL Resolution in `ApiService`
`frontend/lib/services/api_service.dart` resolves the FastAPI base URL per platform:
- **Android Emulator:** `http://10.0.2.2:8000/api/v1` (routes emulator traffic to host `localhost:8000`)
- **Windows / Web Desktop:** `http://127.0.0.1:8000/api/v1`

> **Physical Device Note:** `10.0.2.2` only works inside an Android emulator. Running on a physical phone requires using `adb reverse tcp:8000 tcp:8000` (with localhost) or updating `ApiService.baseUrl` to your machine's HTTPS/LAN address.

---

## Automated Tests & Build Verification

### Backend (`pytest`)
```powershell
cd D:\Asvanth\SafeRoute\backend
.\venv\Scripts\python.exe -m pytest -v
```
- **Current verified count:** **23 / 23 passed** (`test_reports_and_help.py`: 7, `test_safety_scoring.py`: 10, `test_sos.py`: 6).

### Frontend Static Analysis & Automated Tests
```powershell
cd D:\Asvanth\SafeRoute\frontend
flutter analyze
flutter test
```
- **Static analysis (`flutter analyze`):** **0 issues**.
- **Complete Flutter test suite (`flutter test`):** **40 / 40 passed**:
  - `test/widget_test.dart`: **26 tests** covering Stages 4–9 (Nominatim geocoding, OSRM foot routing, safety scoring, multi-route factor breakdown selection, SOS consent/handoff/dialog regression, community reports, Overpass/Nominatim help points, and Open Directions fallback).
  - `test/satellite_poc_test.dart`: **14 tests** covering the isolated MapLibre satellite PoC (OpenAerialMap, Esri World Imagery, ArcGIS Location Platform auth check, and OpenFreeMap labels).

### Android Debug APK Build
```powershell
cd D:\Asvanth\SafeRoute\frontend
flutter build apk --debug
```
- Produces: `frontend/build/app/outputs/flutter-apk/app-debug.apk`.

---

## Important Behavior Disclosures & External Dependencies

### 1. Demo-Only Authentication (`LoginScreen` & `RegisterScreen`)
- `frontend/lib/screens/auth/login_screen.dart` and `frontend/lib/screens/auth/register_screen.dart` perform local form validation and a short simulated delay before navigating to `MainNavigation`.
- No user accounts database, JWT session, or backend authentication endpoint is currently implemented; users can also tap **Explore as Guest →** on the welcome screen.

### 2. Emergency SOS Behavior & SMS Handoff
- Activating SOS acquires current GPS coordinates only after location permission is checked and requires checking an explicit consent confirmation box before preparing an alert.
- SafeRoute sets `SAFEROUTE_SMS_GATEWAY_ENABLED=false` by default and returns an honest `demo_only` status from `/api/v1/sos/trigger`: **no automated carrier SMS is dispatched and police / `112` emergency centers are never contacted automatically**.
- Tapping **Open Device SMS** (`sms:`/`smsto:` URI) or **Share Alert** pre-fills the message and Google Maps link (`https://maps.google.com/?q=lat,lng`) in the device's messaging/share app — **the user must press Send themselves**.
- National helpline buttons (`112`, `1091`, `108`) confirm explicitly and open the system dialer (`ACTION_DIAL`) without placing an automatic call.

### 3. In-Memory Backend Storage
- Stage 8 SOS alert sessions (`SosService._alerts`) and Stage 9 community safety reports (`CommunityReportsService._reports`) are stored **in memory** inside Python dictionaries.
- Newly submitted community reports (alongside seeded sample demo entries) and SOS session records **reset whenever the FastAPI backend restarts**.
- Trusted emergency contacts configured in the mobile app persist locally on the device via `path_provider` (`EmergencyContactsService`).

### 4. External Map, Geocoding, Routing & Help Point Dependencies
- **OpenStreetMap Tiles (`tile.openstreetmap.org`):** Public tile servers require active internet and follow OSM Tile Usage Policies (intended for prototype/demo scale, not high-volume production).
- **Nominatim (`nominatim.openstreetmap.org`):** Used for destination search (with 700ms debounce and descriptive `User-Agent`) and bounded hospital/police fallback. Subject to OSM usage policy (~1 req/sec).
- **OSRM Foot Engine (`routing.openstreetmap.de/routed-foot/route/v1/foot/`):** Public demo pedestrian routing server. Requires active internet connectivity and can occasionally throttle or time out; no SLA is provided for production traffic.
- **Overpass API (`overpass-api.de`, mirrors `maps.mail.ru`, `overpass.kumi.systems`):** Queries live `amenity=police` and `amenity=hospital` tags for Nearby Help Points. Public Overpass servers frequently experience load timeouts; SafeRoute tries configured mirrors and falls back to Nominatim if Overpass fails, and never fabricates emergency locations if offline. Opening hours and active staffing cannot be verified in real time.
- **Open Directions (`MainActivity.kt` + `HelpPointsService`):** Uses the help point's exact latitude and longitude in `https://www.google.com/maps/dir/?api=1&destination=<lat>,<lng>&travelmode=walking`, trying installed map apps (`geo:` / Google Maps) first and falling back to opening the HTTPS URL in a web browser.
- **Informational Safety Scores:** Stages 6–7 safety scores combine deterministic rules with simulated street lighting/community data and offline fallback heuristics. Scores are advisory estimates only and do not guarantee personal safety.

---

## 10-Stage Development Plan

- [x] **Stage 1 – Project Setup** (Project structure, FastAPI health service, Flutter theme & connectivity)
- [x] **Stage 2 – User Interface** (Welcome, Demo Auth, Home, Map, Profile, SOS screens, navigation menu)
- [x] **Stage 3 – Map & Current Location** (OpenStreetMap, GPS permissions, live user marker)
- [x] **Stage 4 – Destination Search** (Search bar, geocoding autocomplete, destination selection)
- [x] **Stage 5 – Route Generation** (OSRM foot routing engine, walking routes, distance & ETA)
- [x] **Stage 6 – AI-Based Safety Scoring** (Street lighting, road type, community reports, transparent scoring)
- [x] **Stage 7 – Safe Route Recommendation** (Risk comparison, recommendation engine, safety disclaimers)
- [x] **Stage 8 – Emergency SOS** (Consent-confirmed SOS trigger, trusted contacts, Google Maps link, device SMS/Share handoff)
- [x] **Stage 9 – Community Safety Reports** (Anonymous hazard reporting, nearby reports, moderation, OpenStreetMap nearby help points & Open Directions browser fallback)
- [x] **Stage 10 – Testing & Final Presentation** *(Automated backend & Flutter suites passing; architecture, DB schema, and demo script documented in [docs/ARCHITECTURE_AND_DEMO.md](docs/ARCHITECTURE_AND_DEMO.md))*

---

## Phase 3 – Database, Auth, Live AI & Release Build Upgrades

- **PostgreSQL + PostGIS + SQLAlchemy 2.x + Alembic:**
  - Models for `community_reports`, `sos_alerts`, `sos_contact_statuses`, `users`, `user_profiles`, `emergency_contacts`, `user_preferences`, `route_safety_history` (consent-gated), and `emergency_event_records`.
  - Reversible Alembic migration (`backend/alembic/versions/20261205_0001_initial_schema.py`) verified for upgrade/downgrade.
  - Safe in-memory fallback when `DATABASE_URL` is unset, plus live readiness reporting in `GET /api/v1/health/`.
- **Authentication, Security & Hardening:**
  - `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me` using PBKDF2-SHA256 password hashing and HS256 Bearer JWTs.
  - `GET/PATCH /api/v1/profile/me`, `PUT /api/v1/profile/contacts`, `PATCH /api/v1/profile/preferences`, `POST/DELETE /api/v1/profile/route-history`.
  - Sliding-window rate limiting middleware and configurable CORS (`SAFEROUTE_CORS_ORIGINS`).
- **Gemini Live AI (`gemini-3.5-flash-lite`) + Multilingual Offline Fallback:**
  - Backend-only `x-goog-api-key` auth; verified live `online_ai` responses with automatic multilingual offline fallback across 6 languages (`en`, `ta`, `hi`, `te`, `ml`, `kn`).
- **Map & SOS Enhancements:**
  - Toggleable **Community-Reported Risk Zones** overlay (`CircleLayer`) on `MapScreen` + in-app **Safe Route** button on selected Police Stations & Hospitals.
  - Honest SOS handoff labeling (**"OPENED IN APP (PRESS SEND)"**, `emergency_services_notified: false`) and persistent `emergency_event_records` audit trail (`GET /api/v1/sos/events`).
- **Configurable Backend URL for Physical Devices & Release Builds:**
  - Build with `--dart-define=SAFEROUTE_API_BASE_URL=https://your-api.example/api/v1` (defaults to `10.0.2.2:8000` on Android emulator / `127.0.0.1:8000` on desktop/web).

---

## Testing & Verification Logs

### Stage 10 – Step 1 & Step 2 Verification (Automated Checks PASSED)
- **Backend pytest suite (`.\venv\Scripts\python.exe -m pytest -v`):** **23 / 23 passed** (`2.48s`).
- **Flutter static analysis (`flutter analyze`):** **0 issues**.
- **Flutter test suite (`flutter test`):** **40 / 40 passed** (26 Stage 4–9 tests in `widget_test.dart` + 14 isolated MapLibre PoC tests in `satellite_poc_test.dart`).
- **Android debug APK (`flutter build apk --debug`):** `app-debug.apk` built cleanly.
- **Manual hackathon walkthrough:** Pending Stage 10 Step 3.

### Stage 9 – Community Reports and Nearby Help (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Part A – Community Safety Reports:**
  - Supports 6 categories: `Broken Streetlight`, `Dark Road`, `Harassment Concern`, `Suspicious Activity`, `Road Obstruction`, and `Other`, with optional description and report timestamp.
  - Requests GPS permission explicitly when opening the report dialog (no continuous background tracking).
  - Displays distinguishable category map markers and a scrollable reports list with detail sheets (`Pending`, `Reviewed`, `Resolved`).
  - Explicitly labels reports as **Community-submitted (Unverified)** and marks sample entries as **Demo Sample**.
  - Includes 7-day report expiration, `>48h` stale-report warning badges, 50m/30-min duplicate submission prevention (`HTTP 409`), and strict reporter PII omission.
- **Part B – Nearby Help Points (Genuine OpenStreetMap Data):**
  - Queries genuine `amenity=police` and `amenity=hospital` locations via OpenStreetMap Overpass API (`/api/v1/help-points/nearby` with mirror and Nominatim fallbacks when overloaded, plus direct Overpass fallback when backend is offline).
  - Displays name, category (`Police Station` / `Hospital`), address/coordinates, and calculated distance; allows selecting points on the map and opening Google Maps walking directions (in an installed map app or automatically via browser fallback).
  - Never invents police stations or hospitals when data is unavailable or offline, and clarifies that opening hours/staffing are not verified.
- **Part C – Backend Endpoints & Moderation:**
  - `POST /api/v1/reports`, `GET /api/v1/reports/nearby`, `PATCH /api/v1/reports/{id}/status` (guarded by `X-Moderator-Token`, returning `HTTP 403` when unauthorized), and `GET /api/v1/help-points/nearby`.

### Stage 8 – Emergency SOS (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Backend SOS Service:** Python FastAPI (`/api/v1/sos/trigger`, `/cancel`, `/stop`, `/handoff`, `/status`)
  - Validates explicit user consent (`explicit_consent_confirmed=True` required; HTTP 400 if absent).
  - Builds Google Maps URL (`https://maps.google.com/?q=lat,lng`) and full SOS emergency text.
  - Honestly reports `demo_only` status (`is_demo_mode=True`, `emergency_services_notified=False`) since no carrier SMS gateway or police API is connected.
- **Privacy & Explicit Consent Flow:**
  - GPS location is requested only when the user explicitly activates SOS — never tracked continuously in the background.
  - Confirmation dialog displays selected contacts, optional GPS location toggle, prepared message preview, Google Maps link, and mandatory explicit consent checkbox before any alert is prepared or dispatched.
  - Clear cancellation (`Cancel SOS`) and active stop (`Stop / Cancel Active Alert`) controls available at every step.
- **Trusted Contact Management:**
  - Shared `EmergencyContactsService` lets users choose, add, and remove trusted contacts from both the SOS screen and Profile screen with local storage persistence.
- **Honest Status & Device Fallbacks:**
  - Displays clear status badges: `PENDING`, `DEMO ONLY`, `SENT (DEVICE HANDOFF)`, `FAILED`, `CANCELLED`, and `STOPPED`.
  - Gracefully handles GPS permission denials, disabled GPS, unreachable backend / missing internet, and unavailable SMS apps.
  - Provides user-confirmed device alternatives: **Open Device SMS** (`sms:` URI pre-filled), **Share via Apps** (Android `Intent.ACTION_SEND` chooser), and **Copy Alert**.
  - National Emergency Hotlines (`112`, `1091`, `108`) confirm explicitly before opening the device phone dialer (`tel:`), never auto-calling.

### Stage 7 – Safe Route Recommendation & Factor Breakdown Fix (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Multi-Route Walking Engine:** OpenStreetMap OSRM Foot Profile (`https://routing.openstreetmap.de/routed-foot/route/v1/foot/...`) with `alternatives=3` and via-waypoint alternative generation.
- **Backend Recommendation API:** Python FastAPI endpoint `POST /api/v1/safety/compare-routes` evaluating all candidate paths in parallel across the 5 safety scoring dimensions.
- **Distinguishable Map Visualization & Route Switcher:** Displays all candidate paths simultaneously; tapping between routes updates the overall score badge, risk level pill, recommendation explanation, safety tips, and all 5 individual factor percentages independently.

### Stage 6 – AI-Based Safety Scoring (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Backend Service:** Python FastAPI (`/api/v1/safety/score-route`, `/api/v1/safety/methodology`)
- **Scoring Architecture:** Transparent rule-based weighted evaluation combining 5 safety factors (Street Lighting 25%, Community Reports 25%, Road Characteristics 20%, Nearby Emergency Services 20%, Data Coverage & Reliability 10%) with offline heuristic fallback.

### Stage 5 – Route Generation Manual Verification (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Verified Scenarios:** Walking route generation via OSRM Foot, dual-layer polyline display, distance & ETA display, Fit Map, Clear Route, route regeneration, and Clear Destination reset.

### Stage 4 – Destination Search Manual Verification (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Verified Scenarios:** Nominatim search autocomplete (700ms debounce), destination marker & info card, map panning/recenter.

### Stage 3 – Map & Current Location Manual Verification (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Verified Scenarios:** `ACCESS_FINE_LOCATION` permission prompt, live GPS marker, OpenStreetMap tiles, gestures, recenter, and `+`/`-` zoom buttons.

### Stage 2 – User Interface Manual Verification (PASSED)
- **Environment:** Android Emulator (`emulator-5554` - Google Pixel 7, Android 16 / API 36)
- **Verified Scenarios:** Welcome screen, Guest exploration, `MainNavigation` 4-tab layout, Home, Map, SOS, and Profile UI flows.

### Stage 1 – Project Setup & Environment Verification (PASSED)
- Full-stack `backend/` & `frontend/` structure, Python virtual environment, FastAPI health endpoint, and SafeRoute Material theme.
