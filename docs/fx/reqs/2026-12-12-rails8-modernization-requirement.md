# Requirement: Modernize www_test_server to current Rails

**Date:** 2026-12-12
**Status:** approved (human partner: "I approve this. No further approval is required")

## Goal

The proxy test server runs on a currently supported stack (latest Ruby, latest
Rails, Hotwire frontend), builds as a Docker image again and is covered by a
test suite that actually runs and passes.

## Requirements

- **REQ-1** Ruby 4.0.x and Rails 8.1.x (latest stable at 2026-12-12: Ruby 4.0.10, Rails 8.1.4.1).
- **REQ-2** All existing user-visible features keep their HTTP behavior: string,
  streaming, static, reflectors, generator (XHR), file uploader (virus scan,
  file type, checksums), file downloads (by id and by label), active content,
  meta information (whois, DNS), users/roles administration, login.
- **REQ-3** Frontend uses Hotwire (Turbo + Stimulus) via importmap; jQuery,
  CoffeeScript, Sprockets, Bower vendor files, uglifier and mini_racer are removed.
- **REQ-4** Refile is replaced by Active Storage. A fresh database plus seeds is
  sufficient; no data migration from existing deployments.
- **REQ-5** Test suite: RSpec with model, lib, policy, request and system
  (headless Chrome) specs; runs in Docker with one command; passes; line coverage
  reported by SimpleCov with a minimum threshold.
- **REQ-6** Docker image builds from `docker/latest/Dockerfile` and starts with
  SQLite (default) or Postgres via `DATABASE_URL`; ClamAV via clamd TCP keeps working.
- **REQ-7** Docs (`README.md`, `README.dev.md`, `AGENTS.md` commands) reflect the new stack.

## Non-Goals

- Migrating existing production data or Refile files.
- Visual redesign beyond what the Bootstrap 5.3 upgrade requires.
- Pushing images (`make deploy`) or publishing to a registry.
