# Developer Guide

Developer and tooling documentation for this project. End-user documentation
belongs in `README.md`.

## Prerequisites

Docker (and optionally docker-compose with an external `internal` network). For running specs on the host: Ruby 2.6-compatible toolchain, Bundler, libmagic (`file-devel`/`libmagic-dev`), ClamAV.

## Build

`make build` (default target) runs `bin/docker/build`, which sources `env.sh` and builds `docker/latest/Dockerfile` with `--network $CI_NETWORK_MODE` (default `internal`), tagged `feduxorg/www_test_server:latest`.

## Commands

Every developer-relevant make target and script:

```sh
make build                           # = bin/docker/build: docker build -f docker/latest/Dockerfile
make run                             # = bin/docker/run: run the image on the internal network
make deploy                          # = bin/docker/deploy: docker push the image tag
make setup                           # = bin/setup: install libmagic/ClamAV dev packages
bin/run [cmd]                        # run the image with SQLite in ./db
docker-compose up --force-recreate --abort-on-container-exit --remove-orphans
(cd src && bundle install)
(cd src && bundle exec rake test)    # = bundle exec rspec (also src/bin/test)
(cd src && bundle exec rspec spec/models)   # a single directory or file
```

The `Makefile` targets are `all` (= build), `build`, `deploy`, `run` and `setup`; there is no `help` target. Keep this section in sync with the Makefile and scripts: when a
command or target changes, update these docs in the same commit.

## Test

RSpec suite in `src/spec/`: `cd src && bundle exec rake test` (runs `bundle exec rspec`, also `src/bin/test`). Run a subset with `bundle exec rspec spec/models` or a single file. The top-level `bin/test` is a placeholder.

## Conventions

Helper scripts source `env.sh`; set `CI_DEBUG_TRACE=true` to trace them. Do not put real credentials into `src/.env` or `docker-compose.yml`.
