# SafeRoute – Architecture, Database Schema & Hackathon Demo Guide

> **"Navigate with confidence. Reach help when it matters."**

---

## 1. System Architecture

```mermaid
flowchart TB
    subgraph Mobile["Flutter Android App (6 Languages: EN, TA, HI, TE, ML, KN)"]
        UI["Screens: Welcome, Auth, Home, Map, SOS, AI Assistant, Profile, Settings"]
        Services["Services: ApiService, AuthService, RoutingService, SafetyService, SosService, AiAssistantService"]
        Local["Local Safety Fallbacks: OfflineSafetyAssistant, DemoReports, EmergencyContactsStore"]
    end

    subgraph External["External Open Geospatial & AI Services"]
        OSM["OpenStreetMap Tiles & Nominatim Geocoding"]
        OSRM["OSRM Pedestrian Routing"]
        Overpass["Overpass API + Mirrors (Police & Hospitals)"]
        Gemini["Google Gemini Live AI (gemini-3.5-flash-lite)"]
    end

    subgraph Backend["FastAPI Backend (/api/v1)"]
        MW["CORS + Sliding-Window Rate Limiter"]
        Routers["Routers: health, auth, profile, safety, sos, reports, help_points, assistant"]
        Domain["Services: SafetyScoringEngine, SosService, CommunityReportsService, UserService, AiAssistantService"]
        ORM["SQLAlchemy 2.x + GeoAlchemy2 + Alembic"]
    end

    DB[("PostgreSQL + PostGIS\n(or SQLite / In-Memory Fallback)")]

    UI --> Services
    Services -->|HTTPS/JSON + Bearer JWT| MW --> Routers --> Domain --> ORM --> DB
    Services --> OSM
    Services --> OSRM
    Domain --> Overpass
    Domain -->|x-goog-api-key Header| Gemini
    Services -.->|Offline / Unreachable| Local
```

---

## 2. Database Schema (PostgreSQL + PostGIS / SQLite Dual-Dialect)

```mermaid
erDiagram
    users ||--o| user_profiles : has
    users ||--o| user_preferences : has
    users ||--o{ emergency_contacts : owns
    users ||--o{ route_safety_history : "logs (consent-gated)"
    sos_alerts ||--o{ sos_contact_statuses : tracks

    users {
        string id PK
        string email UK
        string password_hash
        string full_name
        string phone
        boolean is_active
        datetime created_at
    }
    user_profiles {
        int id PK
        string user_id FK
        string preferred_language
        string emergency_note
        string blood_group
    }
    user_preferences {
        int id PK
        string user_id FK
        boolean avoid_dark_streets
        boolean require_consent_before_share
        boolean shake_shortcut_enabled
        boolean store_route_history_consent
    }
    emergency_contacts {
        string id PK
        string user_id FK
        string name
        string phone
        string relation
        boolean is_primary
    }
    route_safety_history {
        string id PK
        string user_id FK
        string origin_label
        string destination_label
        int safety_score
        string risk_level
        float distance_meters
        float duration_seconds
        boolean is_night_mode
    }
    community_reports {
        string id PK
        string category
        text description
        float latitude
        float longitude
        geography location
        datetime reported_at
        datetime expires_at
        string status
        boolean is_demo_data
    }
    sos_alerts {
        string alert_id PK
        string user_id
        string user_name
        string status
        boolean emergency_services_notified
        boolean include_location
        float latitude
        float longitude
        geography location
        boolean explicit_consent_confirmed
    }
    sos_contact_statuses {
        int id PK
        string alert_id FK
        string contact_name
        string phone
        string status
        string channel
    }
    emergency_event_records {
        string id PK
        string alert_id
        string user_id
        string event_type
        string detail
        boolean location_shared
        datetime created_at
    }
```

---

## 3. Core API Surface (`/api/v1`)

| Module | Endpoints | Purpose |
| :--- | :--- | :--- |
| **Health** | `GET /health/` | Service health, DB readiness (`unconfigured`/`connected`/`unavailable`), AI model status |
| **Auth** | `POST /auth/register`, `POST /auth/login`, `GET /auth/me` | PBKDF2-SHA256 user accounts + HS256 Bearer JWT |
| **Profile** | `GET/PATCH /profile/me`, `PUT /profile/contacts`, `PATCH /profile/preferences`, `POST/DELETE /profile/route-history` | Profile, trusted contacts sync, consent-gated route history |
| **Safety** | `POST /safety/score-route`, `POST /safety/compare-routes`, `GET /safety/methodology`, `GET /safety/status` | 5-factor rule-based walking safety index & multi-route ranking |
| **SOS** | `GET /sos/status`, `POST /sos/trigger`, `POST /sos/{id}/cancel`, `POST /sos/{id}/stop`, `POST /sos/{id}/handoff`, `GET /sos/events`, `GET /sos/{id}` | Consent-gated SOS preparation, native device SMS handoff, audit log |
| **Reports** | `POST /reports`, `GET /reports/nearby`, `PATCH /reports/{id}/status` | Anonymous hazard reporting, 50m/30m deduplication, 7-day expiry, moderation |
| **Help Points** | `GET /help-points/nearby` | Live OpenStreetMap police stations & hospitals via Overpass + fallback |
| **AI Assistant** | `GET /assistant/status`, `POST /assistant/chat` | Gemini Live AI (`gemini-3.5-flash-lite`) + multilingual offline fallback |

---

## 4. Security & Privacy Guarantees

- **No Secrets in Client:** Gemini API keys and DB URLs exist only in `backend/.env` and are never compiled into Flutter or returned by APIs.
- **Consent-First Safety:** SOS alerts require `explicit_consent_confirmed=true`; route history storage is disabled by default (`store_route_history_consent=false`).
- **Honest Emergency Handoff:** Native SMS composer launch is labeled **"OPENED IN APP (PRESS SEND)"** (`emergency_services_notified` is always `false` unless a real carrier/dispatch integration is configured).
- **No Fabricated Safety Data:** Safety scoring explicitly documents simulated/rule-based factors (`is_simulated=true`); community reports are labeled unverified/demo where applicable.

---

## 5. Hackathon Live Demo Script (3–4 Minutes)

1. **Multilingual Welcome & Guest/Auth Entry:** Switch language (e.g., English -> Tamil/Hindi) on Welcome Screen; sign in or explore as guest.
2. **Home Dashboard:** Show live Backend Health status pill, AI Assistant card, and quick SOS access.
3. **Map & Safe Route Comparison:** Search a destination, view multi-route walking options ranked by Safety Score, toggle the **Community-Reported Risk Zones** overlay (`layers` button), and tap a Police Station/Hospital to launch an in-app **Safe Route** or external directions.
4. **AI Safety Assistant:** Ask a safety question in English or Tamil; show live `gemini-3.5-flash-lite` response (`online_ai` mode) plus safe disclaimer.
5. **Consent-Gated SOS & Practice Mode:** Walk through SOS consent confirmation, show prepared message with Google Maps link, and point out honest **"OPENED IN APP (PRESS SEND)"** status.
