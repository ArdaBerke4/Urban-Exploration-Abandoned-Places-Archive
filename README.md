# Urban Exploration & Abandoned Places Archive

A three-tier relational database web application designed to systematically document, verify, and preserve abandoned architectural, industrial, and cultural sites before their physical loss. Developed for **CME3401 Database Management Systems** at **Dokuz Eylül University, Department of Computer Engineering**.

---

## Project Overview & Core Functional Pillars

Abandoned factories, hospitals, railway stations, schools, mansions, and military installations form a fragile part of urban and industrial heritage. Currently, information about these sites is scattered across unstructured social media posts and ephemeral forums without source verification, longitudinal condition tracking, hazard warnings, or clear legal classifications. This platform establishes a centralized, verifiable, and searchable relational database archive across six core functional pillars:

1. **Place & Location Cataloging:** Registering abandoned places with `DECIMAL(9,6)` geographic coordinates, construction and abandonment years, normalized administrative locations (`country`, `city`, `district`), reusable classification tags, and non-destructive soft deletion (`is_active`).
2. **Community Explorations & Media Archive:** Recording field exploration visits with an explicit leader and multiple participating users, alongside photo and video media uploads attributed to their uploaders.
3. **Source-Backed History & Legal Status Tracking:** Documenting chronological historical records and time-bounded legal classifications (e.g., `protected_heritage`, `private_property`, `scheduled_for_demolition`, `restricted_military`), each strictly linked to verifiable bibliographic or official sources.
4. **Longitudinal Condition Assessment & Hazard Moderation:** Capturing structural condition assessments over time and enabling users to submit categorized safety hazard reports reviewed by moderators (`open` → `under_review`, `confirmed`, `resolved`, or `rejected`).
5. **Restoration Project & Organization Management:** Connecting abandoned sites with NGOs, municipalities, and heritage foundations by tracking restoration projects and their constituent field activities.
6. **Multi-Criteria Search, Geospatial Discovery & Auditing:** Supporting multi-criteria filtering (by location, tag, year range, hazard severity, legal status, and project status), coordinate-based proximity lookup, summary analytics, and full SQL query logging (`query_log`).

---

## Technology Stack & Architecture

The system follows a clean three-tier relational architecture:

| Tier | Technologies |
|---|---|
| **Frontend** | React 18, Vite, React Router, Axios, React-Leaflet / OpenStreetMap |
| **Backend** | Java 21, Spring Boot 3, Spring Web, Spring Security (Stateless JWT + `@PreAuthorize` RBAC), Spring JDBC + HikariCP, Bean Validation, JDBC SQL Query Logger (`datasource-proxy`) |
| **Database** | PostgreSQL 18 (exclusive relational store — 3NF schema, declarative constraints, PL/pgSQL triggers, analytical views, B-tree & functional indexes) |

---

## Conceptual & Logical Database Design (3NF)

The finalized PostgreSQL 18 schema in [`database/schema.sql`](database/schema.sql) satisfies **Third Normal Form (3NF)** and comprises **19 tables** (15 core domain entities, 3 associative junction tables, and 1 system audit table).

![Crow's Foot ER Diagram](diagrams/er_diagram_crowsfoot_white.png)

### Database Objects Summary

| Category | Count | Objects |
|---|---:|---|
| **Reference Tables** | 5 | `location`, `role`, `tag`, `source`, `organization` |
| **Core Domain Tables** | 2 | `users`, `place` |
| **Junction Tables (M:N)** | 3 | `user_role`, `place_tag`, `exploration_participant` |
| **Dependent Tables** | 8 | `exploration`, `condition_assessment`, `media`, `historical_record`, `hazard_report`, `legal_status`, `restoration_project`, `restoration_activity` |
| **System Audit Table** | 1 | `query_log` (`log_id`, `sql_query`, `executed_at`) |
| **PL/pgSQL Triggers** | 3 | `trg_exploration_leader_participant` (auto-inserts leader as participant), `trg_exploration_participant_keep_leader` (blocks removal of active leader — C-7), `trg_hazard_report_review_stamp` (auto-stamps `reviewed_at` on moderator review — C-10) |
| **SQL Functions & Stored Procedures** | 4 | `fn_places_within_radius` (Haversine proximity search — FR-26), `sp_record_exploration` (T3), `sp_review_hazard_report` (T7 / C-10), `sp_complete_restoration_project` (C-12) |
| **Analytical Views** | 3 | `v_place_current_legal_status`, `v_place_open_hazards`, `v_place_summary` |
| **Performance Indexes** | 27 | Foreign-key B-tree indexes, functional `lower(name)`, `(latitude, longitude)`, `(construction_year, abandonment_year)`, `city`, `report_status`, and `executed_at` |

### Key Design Decisions
- **Referential & Historical Integrity:** Places with dependent records cannot be physically deleted (`ON DELETE RESTRICT` + soft-delete `place.is_active`), preserving historical condition, hazard, and legal records over time (C-15, C-16).
- **Database-Level Business Rules:** Cross-column `CHECK` invariants (e.g., `abandonment_year >= construction_year`, moderator review metadata consistency on `hazard_report`, mandatory `end_date` for completed restoration projects) and PL/pgSQL triggers enforce rules directly inside PostgreSQL.
- **Role-Based Access Control (5 Seeded Roles):** `Explorer`, `Researcher`, `Moderator`, `Administrator`, and `Organization Representative` (affiliated with an `organization` via `users.organization_id` to enforce C-17).
- **Recursion-Safe SQL Query Auditing:** Every application SQL statement is logged to `query_log` with its execution timestamp while skipping statements targeting `query_log` to prevent infinite recursion.

---

## DDL Verification (PostgreSQL 18)

The complete DDL script (`database/schema.sql`) was executed and verified against **PostgreSQL 18.4**, covering:
- Full positive transactional workflows across all 19 tables, triggers, views, and seeded roles.
- **19 negative boundary tests** confirming deterministic rejection of invalid emails, out-of-range coordinates, inverted year/date intervals, missing sources, leader removal from participants, and physical deletion of referenced places.

---

## Repository Structure

```text
.
├── backend/                                         # Java 21 + Spring Boot 3 REST API (JWT, RBAC, Flyway, Open Data Importer)
│   ├── src/main/java/com/urbexarchive/              # Controllers, services, repositories, security, Overpass/Wikidata clients
│   ├── src/main/resources/db/migration/             # Flyway migrations (V1 schema, V2 proximity, V3 normalize, V4 procedures/trigger, R__ auto-seed)
│   ├── .env.example                                 # Environment variable template (DB, JWT, CORS)
│   └── README.md                                    # Backend setup, security highlights & admin importer docs
├── urbex-frontend/                                  # React 18 + Vite + Leaflet interactive map, filters, moderation, restoration & admin UI
│   ├── src/                                         # Pages (Discover, PlaceDetail, PlaceNew, Moderation, Restoration, Reports, Admin, Login)
│   ├── run.bat                                      # One-click Windows dev launcher
│   └── README.md                                    # Frontend setup & architecture notes
├── database/
│   ├── schema.sql                                   # Complete PostgreSQL 18 DDL (19 tables, triggers, views, indexes, seed roles)
│   ├── seed_data.sql                                # Base demo users, roles, organizations & sample records
│   ├── imported_seed.sql                            # Idempotent bulk seed SQL with 3,528 real enriched places across 6 continents (OSM, Wikidata, Wikipedia)
│   └── report_tests.sql                             # Non-destructive Phase III SQL verification suite (DB-1 through DB-12)
├── scraper/                                         # Modular Python open-data & robots.txt-compliant JSON-LD scraper
│   ├── run_scraper.py                               # CLI runner (--source balance-continents / mega-archive / urbex-tr-eu / osm / wikidata / jsonld)
│   ├── urbex_scraper/                               # Overpass, Wikidata, Wikipedia, JSON-LD & PostgreSQL SQL exporter modules
│   ├── tests/                                       # Unit test suite
│   └── README.md                                    # Scraper usage & options
├── diagrams/
│   ├── er_diagram_crowsfoot.mmd                     # Mermaid Crow's Foot ER diagram source
│   ├── er_diagram_chen.mmd                          # Mermaid Chen-notation ER diagram source
│   ├── er_diagram_crowsfoot_white.png               # Rendered Crow's Foot ER diagram
│   └── er_diagram_crowsfoot_vertical.png            # Vertical Crow's Foot ER diagram
├── 2024510008_2024510100_2023510154_CME3401_Phase2.pdf
├── 2024510008_2024510100_2023510154_CME3401_Phase2.docx
└── README.md
```

---

## Quick Start (PostgreSQL, Backend & Automatic Seed Data)

### 1. Create the Empty PostgreSQL 18 Database

```sql
CREATE DATABASE urbex_archive;
```

### 2. Configure & Run the Spring Boot Backend (Automatic Schema + Seed Load)

1. Copy `backend/.env.example` to `backend/.env` and set `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, and `JWT_SECRET` (at least 32 characters).
2. Start the API server:
   ```bash
   cd backend
   ./mvnw spring-boot:run   # Windows PowerShell: .\mvnw.cmd spring-boot:run
   ```
   **No manual `psql` commands are required:** on startup, Flyway automatically executes `V1__init_schema.sql`, `V2__proximity_function.sql`, `V3__normalize_locations.sql`, `V4__stored_procedures_and_review_trigger.sql`, and the idempotent repeatable migration **`R__seed_archive_data.sql`** (skipping it on subsequent restarts unless the dataset changes).
3. Verify the API at `http://localhost:8080/api/places` and `http://localhost:8080/api/reports/summary`.

### 3. Run the React + Leaflet Frontend

```bash
cd urbex-frontend
npm install
npm run dev   # or double-click run.bat on Windows
```
Open `http://localhost:5173` (Vite proxies `/api` requests to `http://localhost:8080`).

### 4. Verify Database Objects & Automated Tests
- **Phase III SQL Verification (DB-1 to DB-12 — triggers, views, cascades, stored procedures, proximity):**
  ```bash
  psql -v ON_ERROR_STOP=1 -U postgres -d urbex_archive -f database/report_tests.sql
  ```
- **Backend JUnit 5 tests (`13` cases):** `cd backend && ./mvnw test`
- **Python scraper unit tests (`6` cases):** `python -m unittest discover -s scraper/tests -v`

*(Demo accounts auto-seeded with password `UrbexDemo123!`: `admin_demo`, `moderator_demo`, `researcher_demo`, `explorer_demo`, `orgrep_demo`.)*

*(Optional manual CLI load if working with `psql` directly outside Spring Boot:)*
```bash
psql -U postgres -d urbex_archive -f database/schema.sql
psql -U postgres -d urbex_archive -f database/seed_data.sql
psql -U postgres -d urbex_archive -f database/imported_seed.sql
```

### Seed Dataset Overview (All UI Tabs Pre-Populated)

The auto-seeded dataset (`R__seed_archive_data.sql` / `database/imported_seed.sql`) populates **3,528+ real abandoned & ruined places** across **60+ countries and all 6 inhabited continents** (Europe & Turkey, North America, Asia, Africa, South America, and Oceania) sourced from Wikidata, Wikipedia/Wikimedia Commons, and OpenStreetMap with **100% coverage** across every detail tab:

| UI Tab | Database Table(s) | Coverage | Highlights |
|---|---|---:|---|
| **History** | `historical_record` + `source` | **100%** | Verifiable Wikipedia/Wikidata/OSM sources, catalog & abandonment milestones (C-14) |
| **Legal status** | `legal_status` | **100%** | Source-backed classifications (`protected_heritage`, `restricted_military`, `private_property`, `public_property`, `under_restoration`, `scheduled_for_demolition`) |
| **Hazards** | `hazard_report` | **100%** | Category-matched hazards (`structural`, `asbestos`, `chemical`, `fall`, `flooding`, `security`, `electrical`, `animal`) across `open`, `under_review`, `confirmed`, and `resolved` states (C-10) |
| **Condition** | `condition_assessment` | **100%** | Baseline structural assessments (`ruined`/`poor`/`fair`) plus 2-year longitudinal history on ~1/3 of sites (C-16) |
| **Explorations** | `exploration` + `exploration_participant` | **100%** | Field visit logs with auto-enrolled leaders (`C-7` trigger) and team participants |
| **Restoration** | `restoration_project` + `restoration_activity` | **100%** | Active, planned, and completed (`C-12`) conservation projects with survey/repair activities across 6 organizations |
| **Media** | `media` | **~68% (2,421+)** | Real Wikimedia Commons / Wikipedia photographs (no placeholder or broken URLs) |

### 5. Open Data Import (Admin API & Python Scraper)
- **Spring Boot Admin Endpoints (`ROLE_ADMINISTRATOR`):**
  - `POST /api/admin/import/overpass` — import places from the OpenStreetMap Overpass API (`countryCode`/`city` or bounding box, with `dryRun` preview).
  - `POST /api/admin/import/wikidata` — import places, dates, Wikipedia sources, and Wikimedia Commons photos via Wikidata SPARQL.
- **Python Seed Generator (`scraper/`):**
  ```bash
  pip install -r scraper/requirements.txt
  python scraper/run_scraper.py --source urbex-tr-eu
  ```
  See [`scraper/README.md`](scraper/README.md) and [`backend/README.md`](backend/README.md) for full details.

---

## Team

- **Arda Berke Aday**
- **Baran Öztürk**
- **Kamil Irmak**

*Dokuz Eylül University — Engineering Faculty, Department of Computer Engineering (CME3401, 2026–2027 Fall)*
