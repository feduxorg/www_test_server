# Developer Guide

Developer and tooling documentation for the HTTP proxy test server. User
documentation (running the image, endpoints, configuration) is in
[README.md](README.md). The default branch is `master`.

## Prerequisites

Only Docker is needed on the host. Ruby, gems, Chromium and ClamAV client
tools live in images:

| Tool | Version | Where |
| --- | --- | --- |
| Docker (+ Compose plugin) | | host |
| Ruby | 4.0.10 (`src/.ruby-version`, `RUBY_VERSION` in both Dockerfiles) | images |
| Rails | 8.1 (`src/Gemfile.lock`) | images |
| Bundler | `BUNDLED WITH` in `src/Gemfile.lock` | images |

Key gems: rails 8.1, puma, propshaft, importmap-rails, turbo-rails,
stimulus-rails, dartsass-rails, haml-rails 3, devise 5, pundit 2.5,
sqlite3 2, pg 1.6, rspec-rails 8, capybara + cuprite, simplecov.
Front end: Turbo + Stimulus via importmap (no Node build), Bootstrap 5.3.8
vendored under `src/vendor/` (SCSS compiled by Dart Sass, JS bundle pinned in
`src/config/importmap.rb`).

## Development toolbox: `bin/docker/dev`

`bin/docker/dev <cmd>` runs any command in the image `www_test_server:dev`
(`docker/dev/Dockerfile`, Ruby 4.0 + Chromium + `file`) with `./src`
mounted at `/srv/app`, running as uid 1000, gems cached in the volume
`www_test_server_bundle`. `RAILS_ENV` defaults to `test`; `COVERAGE` and
`COVERAGE_MINIMUM` are passed through. No port is published unless
`DEV_PORT` is set.

```bash
make dev-setup                                   # (re)build toolbox, bundle install
bin/docker/dev bin/rails db:prepare              # test DB
bin/docker/dev bundle exec rspec                 # full suite incl. system specs
bin/docker/dev bundle exec rspec spec/requests   # one directory
bin/docker/dev bundle exec rspec spec/requests/string_spec.rb:58
bin/docker/dev bundle exec bundler-audit check --update
RAILS_ENV=development bin/docker/dev bin/rails zeitwerk:check
RAILS_ENV=development bin/docker/dev bin/rails console
```

Development server (runs inside the toolbox, published on the host):

```bash
RAILS_ENV=development bin/docker/dev bin/rails db:prepare
DEV_PORT=3000 RAILS_ENV=development bin/docker/dev bin/dev   # Puma + dartsass watcher
# open http://localhost:3000/
```

## Make targets

| Target | Description |
| --- | --- |
| `all` (default) | Same as `build` |
| `build` | `bin/docker/build`: production image `feduxorg/www_test_server:latest` |
| `test` | `bin/docker/test`: build the `test` stage of `docker/latest/Dockerfile` and run the RSpec suite in it |
| `dev-setup` | Rebuild the dev toolbox and `bundle install` into the gem volume |
| `run` | `bin/docker/run`: run the image on network `internal`, port 3000 published |
| `deploy` | `bin/docker/deploy`: `docker push` the image tag (public registry; only on request) |

## Scripts

Scripts can run from any directory (they `cd` to the repository root and
`source ./env.sh`). `env.sh` defaults can be overridden from the environment
(`: ${VAR:=default}`), e.g. `CI_COMMIT_SHA=dev make build`. Set
`CI_DEBUG_TRACE=true` to trace them.

| Script | What it does |
| --- | --- |
| `bin/docker/build [args]` | Build the image; extra args go to `docker build` (e.g. `--target test`) |
| `bin/docker/test [rspec args]` | Build the `test` stage and run `rspec` in it |
| `bin/docker/dev <cmd>` | Run a command in the dev toolbox (see above) |
| `bin/docker/run [args]` | Run the image on `internal`; extra args go to `docker run` |
| `bin/docker/deploy [args]` | Push the image tag |
| `bin/run [cmd]` | Run the image standalone with SQLite/uploads persisted in `./db`; `cmd` replaces the server |
| `bin/setup` | Create the `internal` network, build the toolbox, install gems, prepare the test DB |
| `bin/test` | Same as `bin/docker/test` |
| `bin/deploy` | Placeholder |

`env.sh` defaults: `CI_PROJECT_PATH=feduxorg/www_test_server`,
`CI_COMMIT_SHA=latest`, `CI_NETWORK_MODE=internal` (for `docker run`),
`CI_BUILD_NETWORK_MODE=default` (for `docker build`),
`CI_DOCKER_FILE=docker/latest/Dockerfile`, no `CI_REGISTRY`.

## Test

The RSpec suite in `src/spec/`:

| Directory | Content |
| --- | --- |
| `spec/lib` | Domain library `TestServer::*` (command runner, virus/file type detection, checksums, encoders, ...) |
| `spec/models`, `spec/policies`, `spec/helpers` | Models, Pundit policies, helpers |
| `spec/requests` | HTTP behavior per endpoint (status codes, headers, bodies, authorization) |
| `spec/system` | Browser specs with Cuprite/headless Chromium (navigation, Stimulus generator) |

SimpleCov measures line and branch coverage and fails the run below 85 %
line coverage (`COVERAGE_MINIMUM` to change, `COVERAGE=false` to disable).
The HTML report lands in `src/coverage/`. State at the Rails 8 upgrade:
200 examples, 97 % line / 91 % branch coverage.

External tools are stubbed in the specs (`clamdscan`, `file`, DNS, WHOIS); the
production image was additionally smoke-tested against a real clamd and
PostgreSQL 17.

Manual check of a running container (host):

```bash
curl -i http://localhost:3000/up
curl -s 'http://localhost:3000/test_server/string/plain?count=10'
curl -sN -w '\n%{time_total}s\n' 'http://localhost:3000/test_server/streaming/plain?count=3&wait=1000'
```

## Releases and deploys

There is no CI configuration in this repository. Releasing means building,
testing and pushing the image by hand: `make test && make build && make
deploy` (pushes `feduxorg/www_test_server:latest`; set `CI_COMMIT_SHA=<tag>`
for a versioned tag). Changelog entries go under `## [Unreleased]` in
[CHANGES.md](CHANGES.md) (Keep a Changelog).

## Conventions

- Say whether a command runs on the host, in the dev toolbox
  (`bin/docker/dev`), inside the image (`docker exec -it www_test_server-1
  bash`) or under Docker Compose.
- `src/.env` and `docker-compose.yml` contain development defaults only (for
  example the Postgres password `Test123`); never add real credentials.
- Do not upgrade Ruby or Rails as a side effect of a small fix.
- Domain code lives in `src/lib/test_server/` (Zeitwerk-autoloaded,
  namespace `TestServer`); the Rails application module is `WwwTestServer`.

## Known issues

- `bin/deploy` is a placeholder.
- No Content Security Policy: the active content test page needs inline
  JavaScript (`src/config/initializers/content_security_policy.rb`).
- Mail delivery is not configured (registration mails are not sent).
