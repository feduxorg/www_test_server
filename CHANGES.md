# Changelog

All notable changes to this project are documented here.
Format follows Keep a Changelog (https://keepachangelog.com).

## [Unreleased]

### Added

- Health check endpoint `GET /up`.
- `make test` / `bin/docker/test`: RSpec suite in the `test` stage of the
  production Dockerfile (Chromium for system specs); `bin/test` runs it too.
- `bin/docker/dev` + `docker/dev/Dockerfile`: development toolbox, no Ruby on
  the host needed (`make dev-setup`).
- New RSpec suite (lib, models, policies, helpers, requests, Cuprite system
  specs) with SimpleCov line/branch coverage and an 85 % minimum.
- `ADMIN_EMAIL` / `ADMIN_PASSWORD` for the seeded administrator;
  `FORCE_SSL` / `ASSUME_SSL` opt-in for HTTPS deployments; `STORAGE_PATH`
  for uploads and the persisted `secret_key_base`.

### Changed

- Ruby 2.6 → 4.0.10, Rails 5.2 → 8.1 (`load_defaults 8.1`, Zeitwerk,
  Propshaft); application module renamed to `WwwTestServer`.
- Front end: jQuery/Sprockets/sass-rails/Bootstrap 5.1 gem → Hotwire (Turbo + Stimulus via
  importmap), Bootstrap 5.3 (vendored, Dart Sass); the XHR generator is a
  Stimulus controller. Turbo prefetching is disabled so proxies see no extra
  requests.
- Uploads: Refile → Active Storage (Disk). Existing databases and uploads
  are not migrated; start with an empty database.
- Devise 5, Pundit 2.5, haml-rails 3 (HAML 6), puma 7+, sqlite3 2, pg 1.6.
- User toggles (`approve`, `removable`) are `PATCH` requests; logout and
  delete links use Turbo (`DELETE` with confirmation).
- Container start: `src/bin/docker-entrypoint` replaces `Init` (wait for
  DB, render clamd config with envsubst instead of `envtpl`,
  `db:prepare` incl. seeds); Puma binds `0.0.0.0:3000`; runs as uid 1000
  under dumb-init with jemalloc.
- docker-compose: PostgreSQL 17 with health check, multi-arch
  `clamav/clamav-debian`, persistent `/db` volume, Traefik v2 labels.
- `string/sleep` returns deterministic plain data (was random data).
- Helper scripts run with bash from any directory; `docker build` no longer
  uses the `internal` network (`CI_BUILD_NETWORK_MODE`).

### Fixed

- `string/sleep` did not wait at all; it now waits `wait` milliseconds
  (default 1000, max 300000) as documented.
- `ACTION_MAILER_DEFAULT_URL` raised `NoMethodError` at boot
  (`heuristric_parse` typo).
- `reflectors/request_body` returned an empty body for non-form content
  types (now uses the raw request body).
- Meta information page was reachable without login.
- Double-escaped output in reflector and upload pages.
- External commands (`clamdscan`, `file`) are spawned with an argument
  vector instead of a shell string, so upload paths with spaces or shell
  metacharacters can no longer break the scan or inject commands.
- Removed the unused `DEFAULT_MAIL_URL_HOST` and the `libmagic` host
  dependency.
