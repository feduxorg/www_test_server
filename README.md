# Webserver to test HTTP proxies

A Rails web application that acts as a test target for HTTP proxies. It
serves generated strings and streams (plain, random, EICAR test virus),
reflects request headers, bodies and the client IP, triggers DNS and WHOIS
requests, and lets users upload and download files that are virus-scanned
with ClamAV. Authentication and authorization use Devise and Pundit. The app
ships as the Docker image `feduxorg/www_test_server` listening on port 3000.

## Quick start

Prerequisites: Docker. For the full stack: docker-compose and an existing
Docker network named `internal` (`docker network create internal`).

```bash
docker pull feduxorg/www_test_server
docker run --name www_test_server-1 --rm -p 3000:3000 feduxorg/www_test_server
# open http://localhost:3000/
```

The container waits for its database, runs the migrations, renders the
ClamAV client config and starts Puma (see `src/Init`). Without further
configuration it uses SQLite inside the container and expects clamd at
`clamav-1:3310`.

## Build image

~~~bash
bin/docker/build    # = make build; tags feduxorg/www_test_server:latest
~~~

`bin/docker/build` builds with `--network internal` by default; create that
network first or override it: `CI_NETWORK_MODE=bridge bin/docker/build`.

## Download images

~~~bash
docker pull feduxorg/www_test_server
~~~

## Run image

Make sure no other server process is bound to port 3000 locally.

~~~bash
# Maybe use need to run this command with `sudo` prefixed
docker run \
  --name www_test_server-1 \
  --rm \
  -p 3000:3000 \
  feduxorg/www_test_server
~~~

Alternatively install `docker-compose` and run the whole bunch of images
(web, Postgres 11 as `test-db-1`, ClamAV as `test-av-1`, all on the external
network `internal`):

~~~
# Maybe use need to run this command with `sudo` prefixed
docker-compose up \
  --force-recreate \
  --always-recreate-deps \
  --abort-on-container-exit \
  --renew-anon-volumes \
  --remove-orphans
~~~

To keep a SQLite database on the host between runs, `bin/run` mounts `./db`
into the container:

~~~bash
bin/run    # docker run -it -e DATABASE_URL=sqlite3:/db/production.sqlite3 -v $PWD/db:/db feduxorg/www_test_server:latest
~~~

## Usage

All test endpoints live under `/test_server/`; the dashboard at `/` links to
them. Most `string` and `streaming` endpoints accept `count` (amount of
output, default 1), `base64` and `gzip` (default `false`); `string/sleep` also
takes `wait` (milliseconds, default 1000).

| Path | What a proxy sees |
| --- | --- |
| `/test_server/string/plain`, `/random`, `/eicar`, `/sleep` | Generated plain, random or EICAR string; `sleep` delays the response |
| `/test_server/streaming/plain`, `/random`, `/eicar` | The same content as a streamed response |
| `/test_server/reflectors/request_headers` | The request headers as received |
| `/test_server/reflectors/request_body` (GET form, POST) | The posted request body |
| `/test_server/reflectors/client_ip_address` | The client IP as seen by the server (`request.remote_ip`) |
| `/test_server/reflectors/params` | The query/form parameters |
| `/test_server/active_content/javascript` | Active content (JavaScript) |
| `/test_server/file_downloads` | Uploaded files for download; `/test_server/file_downloads/by-label/<label>` by label |
| `/test_server/file_uploader/upload` | Upload form (GET) and upload (POST) |
| `/test_server/dns_requests/host_name/new`, `/ip_address/new` | Trigger DNS lookups (login required) |
| `/test_server/whois_requests/new` | Trigger a WHOIS request (login required) |
| `/test_server/generator` | JavaScript load generator (login required) |

Examples (paths from `src/config/routes.rb`, parameter names from the
controllers):

~~~bash
curl -s 'http://localhost:3000/test_server/string/plain?count=100'
curl -s 'http://localhost:3000/test_server/string/sleep?wait=5000'          # slow response, e.g. for proxy timeouts
curl -s 'http://localhost:3000/test_server/string/eicar' -o eicar.txt       # should be blocked by a scanning proxy
curl -s 'http://localhost:3000/test_server/streaming/random?count=1000&gzip=true' -o random.gz
curl -s -H 'X-Test: 1' 'http://localhost:3000/test_server/reflectors/request_headers'
~~~

## Pre-seeding

The image includes a script `/srv/app/Init` (the container command) which
waits for the database, migrates it and starts the application. The seeds
(`src/db/seeds.rb`) set up the roles `admin`, `user` and `guest` and create a
user called `admin@example.org` with password `*Test123`. After creating
another `admin`-user you can safely remove the bootstrapped admin user.

~~~
docker exec -it www_test_server-1 bash
rake db:seed
~~~

## Database

If you want to run another database than SQlite you need to pass the
`DATABASE_URL`-environment variable to the container.

~~~
# SQLite
DATABASE_URL="sqlite3:db/development.sqlite3"

# mind the / at the very beginning of the path
DATABASE_URL="sqlite3:/db/production.sqlite3"

# Postgres
# Make sure your hostname does not include "underscores"
# this does not work with the default URL library used by ruby
DATABASE_URL="postgresql://user:password@host/database?pool=5&encoding=unicode"
~~~

*Run the container*

~~~
docker run \
  --name www_test_server-1 \
  -e DATABASE_URL="postgresql://user:password@host/database?pool=5&encoding=unicode" \
  --rm \
  -ti \
  -p 3000:3000 \
  feduxorg/www_test_server
~~~

## Configuration

Environment variables read by the image and the app:

| Variable | Default | Purpose |
| --- | --- | --- |
| `DATABASE_URL` | `sqlite3:db/production.sqlite3?timeout=10000` | Database connection |
| `CLAMAV_CLAMD_TCP_ADDRESS` | `clamav-1` | Host of the ClamAV daemon |
| `CLAMAV_CLAMD_TCP_SOCKET` | `3310` | Port of the ClamAV daemon |
| `LOGIN_VIA_SSL` | `true` | Require SSL for login (`true` or `1`) |
| `TEST_SERVER_NAME_SERVERS` | | Space-separated name servers for the DNS request tests |
| `RAILS_SERVE_STATIC_FILES`, `RAILS_LOG_TO_STDOUT` | | Standard Rails switches (any value enables them) |
| `RAILS_MAX_THREADS` | | Puma threads |
| `ACTION_MAILER_DEFAULT_URL` | `{ host: 'localhost', port: 3000 }` | Host/port used in mails (e.g. registration) |

## Authentication and Authorization

All users and (hashed) passwords are stored in the same database "Rails" uses.
Users can use most features of the web application. But only administrators
are able to:

* Create new and modify existing users
* Upload new/Change existing/Delete existing files

After adding a user you need to approve it. Otherwise the user cannot sign in.

## Modify image

### Modify Domain for registering users

The host and port used in mails (`config.action_mailer.default_url_options`)
come from `TestServer::Config.action_mailer_default_url` in
`src/lib/test_server/config.rb`. By default it's `{ host: 'localhost',
port: 3000 }`; set `ACTION_MAILER_DEFAULT_URL` to change it (see the known
issue in [README.dev.md](README.dev.md#known-issues) first).

## Repository layout

| Path | Content |
| --- | --- |
| `src/` | The Rails 5.2 app: `app/`, `config/`, `db/` (migrations, schema, seeds), `lib/test_server/`, `spec/` (RSpec), `Gemfile`, `Rakefile`, `Init` |
| `docker/latest/Dockerfile` | Multi-stage image (Ruby 2.6, `envtpl` generator); `docker/latest/root/` is copied into the image |
| `docker-compose.yml` | Web + Postgres 11 + ClamAV on the external `internal` network |
| `bin/` | Helper scripts (`docker/{build,run,deploy,setup}`, `run`, `setup`); they source `env.sh` |
| `Makefile` | `build`, `run`, `deploy`, `setup` wrappers |

## For agents and contributors

- [AGENTS.md](AGENTS.md): agent instructions, layout and safety rules.
- [README.dev.md](README.dev.md): toolchain, make targets, scripts, tests and
  known issues.
- [REQUIREMENT.md](REQUIREMENT.md): strategic requirement.
- [CHANGES.md](CHANGES.md): changelog.
- [LICENSE.txt](LICENSE.txt): licence.
