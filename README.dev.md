# Developer Guide

Developer and tooling documentation for the HTTP proxy test server. User
documentation (running the image, endpoints, configuration) is in
[README.md](README.md). The default branch is `master`.

## Prerequisites

| Tool | Version found | Notes |
| --- | --- | --- |
| Docker | | Image builds and runs; `bin/docker/build` and `bin/docker/run` use the network `internal` (`docker network create internal`) |
| docker-compose | file format `3` | Optional full stack; needs the external network `internal` |
| Ruby | 2.6 (`FROM ruby:2.6` in `docker/latest/Dockerfile`; no `.ruby-version`) | Needed to run specs on the host; current Ruby 3.x will not install the locked gems |
| Bundler | 2.3.8 (`BUNDLED WITH` in `src/Gemfile.lock`) | |
| libmagic headers, ClamAV | | `make setup` installs them on Fedora, CentOS, Debian (libmagic only), Alpine, Arch |

Key gems (`src/Gemfile.lock`): rails 5.2.7, devise 4.8.1, pundit 2.2.0,
puma 5.6.4, pg 1.3.5, sqlite3 1.4.2, rspec-rails 3.9.1; `refile` comes from
its GitHub repository.

## Make targets

The Makefile has no `help` target (gap). Every target:

| Target | Description |
| --- | --- |
| `all` (default) | Same as `build` |
| `build` | `bin/docker/build`: `docker build --network $CI_NETWORK_MODE -f docker/latest/Dockerfile -t feduxorg/www_test_server:latest .` |
| `run` | `bin/docker/run`: run the image interactively on network `internal`, current directory mounted at `/local_data`, container name `www_test_server-latest-1` |
| `deploy` | `bin/docker/deploy`: `docker push feduxorg/www_test_server:latest` (public registry; only on request) |
| `setup` | `bin/setup`: install libmagic/ClamAV development packages for the host OS |

## Scripts

All scripts must run from the repository root: they `source ./env.sh`, whose
defaults can be overridden from the environment (`: ${VAR:=default}`), e.g.
`CI_COMMIT_SHA=dev make build`. Set `CI_DEBUG_TRACE=true` to trace the
`bin/docker/*` scripts and `bin/run`.

| Script | What it does |
| --- | --- |
| `bin/docker/build [args]` | Build the image; extra args go to `docker build` |
| `bin/docker/run [args]` | Run the image; extra args go to `docker run` before the image name (e.g. `-p 3000:3000`) |
| `bin/docker/deploy [args]` | Push the image tag |
| `bin/docker/setup` | Detects the OS (os-release, lsb_release, ...); not referenced by the Makefile |
| `bin/run [cmd]` | Run the image with SQLite persisted in `./db` (`-v $PWD/db:/db`); `cmd` replaces the container command |
| `bin/setup` | Install host packages (see `make setup`) |
| `bin/test` | Placeholder: prints `Define test runner in bin/test` |
| `bin/deploy` | Placeholder: prints `Your deploy here` |
| `src/bin/test` | `bundle exec rake test` |

`env.sh` defaults: `CI_PROJECT_PATH=feduxorg/www_test_server`,
`CI_COMMIT_SHA=latest`, `CI_NETWORK_MODE=internal`,
`CI_DOCKER_FILE=docker/latest/Dockerfile`, no `CI_REGISTRY` (so the tag is
`feduxorg/www_test_server:latest`).

## Test

The RSpec suite in `src/spec/` (models, controllers, requests, features,
routing, views and service specs such as `virus_detector_spec.rb`) is the
test suite.

```sh
cd src
bundle install
bundle exec rake test                 # Rakefile: sh 'bundle exec rspec'
bundle exec rspec spec/models         # one directory
bundle exec rspec spec/virus_detector_spec.rb
```

The suite needs Ruby 2.6. If the host has a newer Ruby, run it in a Ruby 2.6
container with the source mounted, for example:

```sh
docker run --rm -it -v "$PWD/src:/srv/app" -w /srv/app ruby:2.6 \
  bash -c 'apt-get update && apt-get install -y libmagic-dev && gem install bundler:2.3.8 && bundle install && bundle exec rake test'
```

The suite was not run while writing this guide: the agent sandbox has Ruby
3.3 without Bundler, and installing the Ruby 2.6 gem set needs a long,
network-dependent build.

Manual check of a running container:

```sh
curl -sI http://localhost:3000/
curl -s 'http://localhost:3000/test_server/string/plain?count=10'
```

## Releases and deploys

There is no CI configuration in this repository. Releasing means building and
pushing the image by hand: `make build && make deploy` (pushes
`feduxorg/www_test_server:latest`; set `CI_COMMIT_SHA=<tag>` for a versioned
tag). Changelog entries go under `## [Unreleased]` in
[CHANGES.md](CHANGES.md) (Keep a Changelog).

## Conventions

- Say whether a command runs on the host, inside the image
  (`docker exec -it www_test_server-1 bash`) or under docker-compose.
- `src/.env` and `docker-compose.yml` contain development defaults only (for
  example the Postgres password `Test123`); never add real credentials.
- Do not upgrade Ruby or Rails as a side effect of a small fix.

## Known issues

- `src/lib/test_server/config.rb` calls `Addressable::URI.heuristric_parse`
  (typo; Addressable's method is `heuristic_parse`), so setting
  `ACTION_MAILER_DEFAULT_URL` is expected to raise `NoMethodError` at boot.
- The Dockerfile sets `DEFAULT_MAIL_URL_HOST`, which nothing reads.
- `bin/setup`, `bin/docker/*` use `source` and `==` under
  `#!/usr/bin/env sh`; they fail where `sh` is dash (run them with `bash`).
- `bin/docker/build` and `bin/docker/run` default to the Docker network
  `internal`, which must exist.
- `bin/test` and `bin/deploy` are placeholders.
- `src/README.md` is the old upstream README (Travis, Code Climate and
  Coveralls badges for `fedux-org/test_server`) and is out of date.
