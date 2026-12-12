# Webserver to test HTTP proxies

A Rails web application that acts as a test target for HTTP proxies. It
serves generated strings and streams (plain, random, EICAR test virus),
reflects request headers, bodies and the client IP, triggers DNS and WHOIS
requests, and lets users upload and download files that are virus-scanned
with ClamAV. Authentication and authorization use Devise and Pundit. The app
ships as the Docker image `feduxorg/www_test_server` listening on port 3000.

Stack: Ruby 4.0, Rails 8.1, Puma, Hotwire (Turbo + Stimulus via importmap),
Bootstrap 5.3 (Dart Sass), Active Storage, SQLite or PostgreSQL.

## Quick start

Prerequisites: Docker. For the full stack: Docker Compose and an existing
Docker network named `internal` (`docker network create internal`).

```bash
make build    # builds feduxorg/www_test_server:latest
docker run --name www_test_server-1 --rm -p 3000:3000 feduxorg/www_test_server:latest
# open http://localhost:3000/ - login: admin@example.org / *Test123
```

On start the container (`src/bin/docker-entrypoint`):

1. waits for the database when `DATABASE_URL` points to a network service,
2. renders the ClamAV client config `/etc/clamav/clamd.conf`,
3. runs `bin/rails db:prepare` (creates, migrates and seeds a new database),
4. starts Puma on `0.0.0.0:3000`.

Without further configuration it uses SQLite in the volume `/db` and expects
clamd at `clamav-1:3310`. A health check endpoint is available at `/up`.

## Run

Standalone, SQLite and uploads persisted in `./db` on the host:

```bash
bin/run          # docker run -p 3000:3000 -e DATABASE_URL=sqlite3:/db/production.sqlite3 -v $PWD/db:/db ...
bin/run bash     # shell in the container instead of the server
```

Full stack (web, PostgreSQL 17 as `test-db-1`, ClamAV as `test-av-1`, all on
the external network `internal`):

```bash
docker network create internal   # once
make build
docker compose up --force-recreate --abort-on-container-exit --remove-orphans
```

On the `internal` network only (e.g. next to an existing clamd/Postgres):

```bash
make run         # = bin/docker/run; extra args go to docker run
bin/docker/run -e CLAMAV_CLAMD_TCP_ADDRESS=my-clamd
```

## Usage

All test endpoints live under `/test_server/`; the dashboard at `/` links to
them. Most `string` and `streaming` endpoints accept `count` (amount of
output, default 1), `base64` and `gzip` (default `false`). `string/sleep` and
all `streaming` endpoints also take `wait` in **milliseconds** (default
1000; `string/sleep` caps it at 300000).

| Path | What a proxy sees |
| --- | --- |
| `/test_server/string/plain`, `/random`, `/eicar`, `/sleep` | Generated plain, random or EICAR string (`text/plain`, `Cache-Control: no-cache`); `sleep` delays the response |
| `/test_server/streaming/plain`, `/random`, `/eicar` | The same content as `Transfer-Encoding: chunked`, `count` chunks `wait` ms apart |
| `/test_server/reflectors/request_headers` | The request headers as received |
| `/test_server/reflectors/request_body` (GET form, POST) | The raw posted request body |
| `/test_server/reflectors/client_ip_address` | The client IP as seen by the server (`request.remote_ip`) |
| `/test_server/reflectors/params` | The query/form parameters |
| `/test_server/active_content/javascript` | Active content (inline JavaScript) |
| `/test_server/file_downloads` | Uploaded files for download; `/test_server/file_downloads/by-label/<label>` by label |
| `/test_server/file_uploader/upload` | Upload form (GET) and upload with virus scan, file type and checksums (POST) |
| `/test_server/dns_requests/host_name/new`, `/ip_address/new` | Trigger DNS lookups (login required) |
| `/test_server/whois_requests/new` | Trigger a WHOIS request (login required) |
| `/test_server/generator/xhr` | JavaScript (Stimulus) request generator (login required) |
| `/up` | Health check: `200` when the app boots |

Examples (run on the host against a running container):

```bash
curl -s 'http://localhost:3000/test_server/string/plain?count=100'
curl -s 'http://localhost:3000/test_server/string/sleep?wait=5000'          # 5 s delay, e.g. for proxy timeouts
curl -s 'http://localhost:3000/test_server/string/eicar' -o eicar.txt       # should be blocked by a scanning proxy
curl -sN 'http://localhost:3000/test_server/streaming/plain?count=3&wait=1000'   # 3 chunks, 1 s apart
curl -s 'http://localhost:3000/test_server/streaming/random?count=1000&gzip=true' -o random.gz
curl -s -H 'X-Test: 1' 'http://localhost:3000/test_server/reflectors/request_headers'
curl -s --data-binary @some.json 'http://localhost:3000/test_server/reflectors/request_body'
curl -sOJ 'http://localhost:3000/test_server/file_downloads/by-label/<label>'
```

Proxies do not see extra prefetch requests: Turbo link prefetching is
disabled. Forms that render results (upload, DNS, WHOIS) submit as classic
full-page POSTs.

## Pre-seeding

`bin/rails db:prepare` seeds a new database (`src/db/seeds.rb`): the roles
`admin`, `user` and `guest`, the anonymous user and an administrator. Set
`ADMIN_EMAIL` / `ADMIN_PASSWORD` to change the administrator (defaults:
`admin@example.org` / `*Test123`). The seeds are idempotent; to run them
again inside the container:

```bash
docker exec -it www_test_server-1 bin/rails db:seed
```

After creating another `admin` user you can safely remove the bootstrapped
one.

## Database

```bash
# SQLite (default in the image; mind the / at the very beginning of the path)
DATABASE_URL="sqlite3:/db/production.sqlite3"

# PostgreSQL - the hostname must not contain underscores
DATABASE_URL="postgresql://user:password@host/database?pool=5&encoding=unicode"
```

```bash
docker run --name www_test_server-1 --rm -p 3000:3000 \
  -e DATABASE_URL="postgresql://user:password@host/database" \
  feduxorg/www_test_server:latest
```

Existing databases of the Rails 5.2 version are not migrated: start with an
empty database (uploads used Refile; they are now stored with Active
Storage).

## Configuration

Environment variables read by the image and the app:

| Variable | Default (image) | Purpose |
| --- | --- | --- |
| `DATABASE_URL` | `sqlite3:/db/production.sqlite3?timeout=10000` | Database connection |
| `STORAGE_PATH` | `/db/storage` | Uploaded files and the generated `secret_key_base` |
| `SECRET_KEY_BASE` | generated once in `STORAGE_PATH` | Session/cookie secret |
| `CLAMAV_CLAMD_TCP_ADDRESS` | `clamav-1` | Host of the ClamAV daemon |
| `CLAMAV_CLAMD_TCP_SOCKET` | `3310` | Port of the ClamAV daemon |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | `admin@example.org`, `*Test123` | Seeded administrator |
| `LOGIN_VIA_SSL` | `false` | Login/logout links use `https://` (`true` or `1`) |
| `FORCE_SSL`, `ASSUME_SSL` | unset | Redirect to HTTPS / trust a TLS-terminating proxy (`true` or `1`) |
| `TEST_SERVER_NAME_SERVERS` | | Space-separated name servers for the DNS request tests |
| `ACTION_MAILER_DEFAULT_URL` | `localhost:3000` | Host/port used in mails |
| `RAILS_MAX_THREADS` | `3` | Puma threads |
| `LOG_LEVEL` | `info` | Rails log level (logs go to stdout) |

## Authentication and Authorization

All users and (hashed) passwords are stored in the application database.
Users can use most features of the web application, but only administrators
are able to:

* Create new and modify existing users
* Upload new/change existing/delete existing files

After adding a user you need to approve it. Otherwise the user cannot sign in.

## Repository layout

| Path | Content |
| --- | --- |
| `src/` | The Rails 8.1 app: `app/`, `config/`, `db/` (migrations, schema, seeds), `lib/test_server/`, `spec/` (RSpec), `bin/docker-entrypoint` |
| `docker/latest/Dockerfile` | Multi-stage image (Ruby 4.0 slim): `build`, `test` (+ Chromium) and the final production stage; `docker/latest/root/` is copied into the image |
| `docker/dev/Dockerfile` | Development toolbox used by `bin/docker/dev` |
| `docker-compose.yml` | Web + PostgreSQL 17 + ClamAV on the external `internal` network |
| `bin/` | Helper scripts (`docker/{build,test,dev,run,deploy}`, `run`, `setup`, `test`); they source `env.sh` |
| `Makefile` | `build`, `test`, `dev-setup`, `run`, `deploy` wrappers |

## For agents and contributors

- [AGENTS.md](AGENTS.md): agent instructions, layout and safety rules.
- [README.dev.md](README.dev.md): toolchain, make targets, scripts and tests.
- [REQUIREMENT.md](REQUIREMENT.md): strategic requirement.
- [CHANGES.md](CHANGES.md): changelog.
- [LICENSE.txt](LICENSE.txt): licence.
