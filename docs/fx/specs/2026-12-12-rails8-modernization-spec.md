# Spec: Rails 8.1 / Ruby 4.0 / Hotwire modernization

**Date:** 2026-12-12
**Domain:** software
**Status:** approved by human partner (blanket approval, autonomous loop)

## References

- Requirement: `docs/fx/reqs/2026-12-12-rails8-modernization-requirement.md`

## Design Overview

The app is regenerated as a fresh Rails 8.1 skeleton (Ruby 4.0) and the domain
code is ported into it, instead of walking 5.2 → 6.0 → 6.1 → 7.0 → 7.1 → 7.2 → 8.x.
Reason: the existing test suite is stale (wrong routes, boilerplate controller
specs) so a stepwise upgrade has no safety net, and the biggest blockers
(Refile, ruby-filemagic, Poltergeist, Sprockets/CoffeeScript, Bower) must be
replaced anyway.

Components:

- **Web app** (`src/`): Rails 8.1, Propshaft, importmap, Turbo, Stimulus,
  dartsass-rails compiling the existing SCSS against vendored Bootstrap 5.3 SCSS.
  HAML views are kept (haml 6).
- **Domain library** (`src/lib/test_server/`): encoders, checksum calculators,
  virus detector, file type detector, command runner — ported, Ruby 4 clean
  (no OpenStruct), Zeitwerk compatible.
- **Storage**: Active Storage (Disk service under `storage/`, Docker volume)
  for downloadable test files.
- **Auth**: Devise 5 + Pundit 2.5; roles admin/user/guest, approval flow unchanged.
- **Container**: multi-stage Dockerfile on `ruby:4.0-slim`; `test` stage adds
  Chromium for system specs; runtime stage contains `clamdscan` and `file`.
  `envtpl` (Go 1.11 builder) is replaced by `envsubst`.

Trade-offs: a fresh skeleton means config is rewritten by hand (risk of missing
a setting) — mitigated by request specs per feature. Keeping HAML avoids
rewriting ~70 templates.

## Specification

- **[REQ-1]** `src/.ruby-version` = `4.0.10`; Gemfile `rails ~> 8.1.4`; `config.load_defaults 8.1`.
- **[REQ-2]** Routes are unchanged (paths and names). For each route group a
  request spec asserts status, content type and key headers
  (`Cache-Control: no-cache` default, `max-age`/`must-revalidate` with `?expires=`,
  base64/base64_strict/gzip encoders, streaming bodies, EICAR string, reflected
  headers/params/body/IP).
- **[REQ-2]** File type detection uses `file -b <path>` via `CommandRunner` instead
  of `ruby-filemagic` (same libmagic description text, no native extension).
- **[REQ-2]** Inline JavaScript on `active_content/javascript` keeps working:
  no Content Security Policy that blocks inline scripts.
- **[REQ-3]** Stimulus controllers replace jQuery code: `generator` (start/stop/
  reset/clone/repeat XHR runs via `fetch`, results table), plus Turbo
  `data-turbo-method="delete"` / `data-turbo-confirm` for logout and destroy links.
- **[REQ-4]** `TestServer::FileDownload has_one_attached :file`; columns
  `checksum`, `filetype`, `virus_id`, `label`, `user_id` kept; `file_id`,
  `file_filename`, `file_content_type` dropped. Schema regenerated from a single
  squashed migration set (fresh DB allowed).
- **[REQ-5]** RSpec 8 + Capybara + Cuprite; SimpleCov minimum line coverage 85 %;
  `make test` runs `docker build --target test` and `bundle exec rspec`.
- **[REQ-6]** `make build` builds the image; `docker run -p 3000:3000` serves `/`
  with HTTP 200 using SQLite; `DATABASE_URL=postgres://…` supported (pg gem).
- **[REQ-7]** README/README.dev/AGENTS commands updated; `CHANGES.md` entry.

## Verification

1. `make test` → all specs green, coverage ≥ threshold.
2. `make build` → image builds; container smoke test: `curl -i localhost:3000/`,
   `/test_server/string/plain`, `/test_server/streaming/plain?count=2&wait=10`.
