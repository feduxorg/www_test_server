# Rails 8.1 Modernization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Plan-ID:** 744c4ac4

**Spec:** docs/fx/specs/2026-12-12-rails8-modernization-spec.md

**Goal:** Run www_test_server on Ruby 4.0 / Rails 8.1 / Hotwire with a passing, Docker-run RSpec suite and a buildable image.

**Architecture:** Generate a fresh Rails 8.1 skeleton inside a `ruby:4.0` container, then port `lib/test_server`, models, policies, controllers, HAML views and locales into it. Replace Refile with Active Storage, filemagic with `file -b`, jQuery/Coffee with Stimulus, Poltergeist with Cuprite.

**Tech Stack:** Ruby 4.0.10, Rails 8.1.4.1, Propshaft, importmap-rails, turbo-rails, stimulus-rails, dartsass-rails + vendored Bootstrap 5.3.8 SCSS, haml-rails 3, Devise 5, Pundit 2.5, RSpec-Rails 8, Capybara 3.40 + Cuprite, SimpleCov, sqlite3 2.x / pg 1.7.

## Global Constraints

- Ruby `4.0.10`, Rails `~> 8.1.4`, `config.load_defaults 8.1`.
- Route paths and route names unchanged (`/test_server/...`, `root` → dashboard).
- No CSP that blocks inline scripts (active content page).
- No OpenStruct (not a default gem in Ruby 4.0).
- Everything Ruby runs in Docker (`ruby:4.0` images); host has no Ruby.
- Never `make deploy` / `docker push`.
- Commits: `checkpoint(rails8-modernization): task <N> — <summary>` + `Plan-ID: 744c4ac4` trailer.

## Execution notes

On completion mark checkboxes `- [x]` and add `- Commit: <sha>` sub-bullets beneath the task heading.

Dev helper used in all steps (created in Task 1):

```bash
bin/docker/dev <cmd>   # runs <cmd> in the test image with ./src mounted at /srv/app
```

---

## Foundation

### Task 1: Rails 8.1 skeleton + dev/test container
- Commit: a4ea721b40d9e38281a2bb13baa1bca8c39614d3

**Files:**
- Create: `docker/latest/Dockerfile` (stages `base`, `build`, `test`, runtime), `bin/docker/dev`, `bin/docker/test`
- Replace: `src/Gemfile`, `src/Gemfile.lock`, `src/config/**` (from `rails new`), `src/bin/*`
- Delete: `src/bower.json`, `src/vendor/assets/components`, `src/config/secrets.yml`, `src/config/spring.rb`, `src/README.rdoc`, `src/Procfile`, `src/bin/{spring,memcached,logrotate,puma,clamd,freshclam,update}`
- Modify: `Makefile` (add `test`)

- [x] Step 1: `docker run --rm -v $PWD/scratch:/w -w /w ruby:4.0 sh -c "gem install rails -v 8.1.4.1 && rails new test_server --skip-git --skip-docker --skip-kamal --skip-thruster --skip-solid --skip-action-mailbox --skip-action-text --skip-action-cable --skip-jbuilder --skip-test --skip-system-test --skip-ci --skip-rubocop --skip-brakeman --css=sass -d sqlite3"`.
- [x] Step 2: Copy skeleton `config/`, `bin/`, `Gemfile` into `src/`, keep `app/`, `lib/`, `db/seeds.rb`, `config/locales/*`, `config/routes.rb` from old app. Module name `TestServer` → application module renamed `TestServerApp` (implemented as `WwwTestServer`) (avoid clash with domain namespace `TestServer`).
- [x] Step 3: Gemfile adds: devise, pundit, haml-rails, breadcrumbs_on_rails, whois, whois-parser, kramdown, addressable, rack-cors, dotenv-rails, pg, bootstrap SCSS vendored; test: rspec-rails, capybara, cuprite, simplecov, rails-controller-testing.
- [x] Step 4: `bin/docker/dev bundle lock` → Gemfile.lock generated; `bin/docker/dev bin/rails about` prints Rails 8.1.4.1 / Ruby 4.0.10.
- [x] Step 5: Commit.

### Task 2: Domain library port (`lib/test_server`)
- Commit: 63de7e2d2c09ee966fcb1fb9578d5b92b6b9c91a

**Files:** `src/lib/test_server/**`, `src/config/initializers/{to_bool,change_values}.rb`, `src/spec/lib/**`

- [x] Step 1: Write specs: encoders (null/base64/base64_strict/gzip round-trip), `Checksum`, `Sha256Calculator`, `MD5Calculator`, `CommandRunner` (exit status, timeout → 99), `VirusDetector` (missing command message, virus found via fake script exit 1, clean exit 0, ERROR line), `FiletypeDetector` (`file -b` → "ASCII text"), `UploadedFile` (size table, blank?, name), `FileDeleter`, `WebHelper#encode/generate_*`, `ParameterSanitizer`, `String#to_bool`.
- [x] Step 2: Run → fail. Step 3: port code: drop `filemagic`, `OpenStruct` → `Struct`/`Data`, Zeitwerk naming (`md5_calculator.rb` → `MD5Calculator` via inflection acronym `MD5`), remove dead files (server.rb, ui_logger.rb, template_file.rb, process_environment.rb, access_logger.rb, null_access_logger.rb, error_handler.rb, error_messages.rb).
- [x] Step 4: Run → pass. Step 5: Commit.

### Task 3: Models, Active Storage, schema, seeds, policies
- Commit: 60624abb8b6efb9cee6e412582e4537610e9a289

**Files:** `src/app/models/**`, `src/app/policies/**`, `src/db/migrate/*`, `src/db/schema.rb`, `src/db/seeds.rb`, `src/spec/models/**`, `src/spec/policies/**`, `src/spec/factories` (plain helpers, no factory_bot)

- [x] Step 1: Specs: `User` (default role, approve/removable toggles, `active_for_authentication?`, `inactive_message`), `FileDownload` (requires file + unique label, `size`, `mime_type`, `name`), every policy for admin/user/guest(nil).
- [x] Step 2: fail → Step 3: implement (`has_one_attached :file`, squashed migration incl. active_storage tables) → Step 4: pass → Step 5: Commit.

## Web

### Task 4: Controllers, routes, HAML views, request specs
- Commit: db614dd23cd5622cb01b417cf2f39611ae26dcfc

**Files:** `src/app/controllers/**`, `src/app/views/**`, `src/app/helpers/**`, `src/config/routes.rb`, `src/spec/requests/**`

- [x] Step 1: Request specs per group: string (plain/random/eicar/sleep, count, encoders, caching headers), streaming (plain/random/eicar bodies), reflectors (headers, params, body echo, client IP), static (`/static/plain.html`), dashboard + overview pages, generator (auth required), file uploader (upload with/without options → result page shows SHA256/MD5/filetype), file downloads (CRUD as user, by_label download headers `Content-Disposition: attachment`), whois/dns (stub resolver/whois client), users admin, login/logout, errors (404 page status).
- [x] Step 2: fail → Step 3: port controllers (`include Pundit::Authorization`, `ActionController::Live` streaming, Active Storage download via `send_data`/`file.open`), views (haml 6 fixes, `button_to`/turbo data attributes), → Step 4: pass → Step 5: Commit.

### Task 5: Frontend — Propshaft, Bootstrap SCSS, Hotwire, Stimulus generator
- Commit: 347e0ef530e2a20a6436390cf5a6401af86fbc5e

**Files:** `src/app/assets/stylesheets/**`, `src/vendor/stylesheets/bootstrap/**`, `src/app/javascript/**`, `src/config/importmap.rb`, `src/spec/system/**`

- [x] Step 1: System specs (Cuprite): generator XHR start → result row with URL and `ok`; clone opens new window with query; logout via Turbo delete with confirm; active content alert fires; nav dropdown opens.
- [x] Step 2: fail → Step 3: Stimulus `generator_controller.js`, Bootstrap JS via importmap pin (vendored), dartsass build, remove coffee/jQuery → Step 4: pass → Step 5: Commit.

## Delivery

### Task 6: Production image, entrypoint, compose
- Commit: 346ed13be20b04acf1ae272e9013ef989d9b4301

**Files:** `docker/latest/Dockerfile`, `docker/latest/root/**`, `src/bin/docker-entrypoint`, `docker-compose.yml`, `bin/docker/*`, `env.sh`

- [x] Step 1: `make build` succeeds. Step 2: `docker run -d -p 3000:3000` → `curl -i /` 200, `/test_server/string/plain` 200 `no-cache`, streaming works. Step 3: compose file uses postgres:17 + clamav. Step 4: Commit.

### Task 7: Coverage gate + docs
- Commit: 57c6567f6170fd661be683c1fe6f4c8e96085b7d

**Files:** `src/spec/spec_helper.rb` (SimpleCov minimum 85), `README.md`, `README.dev.md`, `AGENTS.md`, `CHANGES.md`

- [x] Step 1: `make test` green with coverage ≥ 85 %. Step 2: docs updated. Step 3: Commit.
