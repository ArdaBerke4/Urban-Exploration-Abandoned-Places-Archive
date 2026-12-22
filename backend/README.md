# Urban Exploration & Abandoned Places Archive — Backend (Spring Boot 3)

Java 21 + Spring Boot 3 REST API implementing the Phase 2/3 relational schema (`PostgreSQL 18`), stateless JWT authentication, role-based `@PreAuthorize` guards, atomic `@Transactional` workflows (`T1`–`T10`), Flyway migrations (`V1`–`V4` + repeatable `R__seed_archive_data.sql`), and automatic JDBC SQL query logging (`query_log`).

## Prerequisites
- **Java 21** (or newer JDK with `--release 21`)
- **PostgreSQL 18** with database `urbex_archive`

## Quick Start
1. Create the PostgreSQL database:
   ```sql
   CREATE DATABASE urbex_archive;
   ```
2. Copy `.env.example` to `.env` (or export environment variables):
   - `DB_URL` (default: `jdbc:postgresql://localhost:5432/urbex_archive`)
   - `DB_USERNAME`, `DB_PASSWORD`
   - `JWT_SECRET` (at least 32 characters)
3. Run the application (Flyway automatically applies `V1__init_schema.sql`, `V2__proximity_function.sql`, `V3__normalize_locations.sql`, `V4__stored_procedures_and_review_trigger.sql`, and the repeatable `R__seed_archive_data.sql` seed):
   ```bash
   ./mvnw spring-boot:run
   ```
4. (Optional) Run the non-destructive Phase III SQL verification script (`DB-1`–`DB-12`):
   ```bash
   psql -v ON_ERROR_STOP=1 -U postgres -d urbex_archive -f ../database/report_tests.sql
   ```

## Security Highlights
- **Stateless JWT** (`HS256`, startup secret-length validation `>= 256 bits`, `jti`-based logout denylist).
- **BCrypt** password hashing (strength 12) + strong password policy + generic login failure responses.
- **RBAC** via `@PreAuthorize` across all 5 database roles (`Explorer`, `Researcher`, `Moderator`, `Administrator`, `Organization Representative`) plus C-17 organization ownership checks.
- **100% Parameterized JDBC** queries (SQL injection prevention); `query_log` records parameterized SQL templates without leaking bound secrets.
- **Rate Limiting** on `/api/auth/login` and `/api/auth/register`.
- **Media Upload Hardening**: URL scheme/SSRF validation + multipart magic-byte verification (JPEG, PNG, WebP, MP4, WebM), size limits, and UUID filenames.
- **Coordinate Privacy**: Approximate coordinates returned to unauthenticated guests for `protected_heritage` and `restricted_military` places; exact coordinates for authenticated users.

## Open Data Importer (Admin Only)
Administrators (`ROLE_ADMINISTRATOR`) can import real abandoned/ruined place records directly into PostgreSQL (`location`, `place`, `tag`, `place_tag`, `source`, `historical_record`, and optional Wikimedia `media`) without duplicating existing places:
- `POST /api/admin/import/overpass` — fetches places from the OpenStreetMap Overpass API by `countryCode` + optional `city` (or bounding box `minLat`/`minLon`/`maxLat`/`maxLon`), `limit` (1–200), and `dryRun` (`true` previews without inserting).
- `POST /api/admin/import/wikidata` — fetches places from the Wikidata SPARQL API by optional `countryCode`, `limit` (1–200), `includeMedia` (`true` imports Wikimedia Commons photo URLs), and `dryRun`.
