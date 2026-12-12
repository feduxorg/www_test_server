# syntax=docker/dockerfile:1
#
# Stages:
#   base    - Ruby runtime + OS packages shared by every stage
#   build   - installs gems (all groups) and precompiles assets
#   test    - build + Chromium for system specs (`make test`)
#   (final) - slim production image (`make build`)

ARG RUBY_VERSION=4.0.10

######
FROM ruby:${RUBY_VERSION}-slim AS base

WORKDIR /srv/app

RUN apt-get update -qq \
  && apt-get install --no-install-recommends -y \
       ca-certificates curl dumb-init file gettext-base libjemalloc2 libpq5 libsqlite3-0 libyaml-0-2 netcat-openbsd \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives

ENV BUNDLE_PATH="/usr/local/bundle" \
    RACK_HOST="0.0.0.0" \
    PORT="3000"

######
FROM base AS build

RUN apt-get update -qq \
  && apt-get install --no-install-recommends -y build-essential git libpq-dev libyaml-dev pkg-config \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives

COPY src/Gemfile src/Gemfile.lock src/.ruby-version ./
RUN bundle install --jobs 8 \
  && rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git

COPY src/ ./
RUN bundle exec bootsnap precompile app/ lib/ \
  && SECRET_KEY_BASE_DUMMY=1 RAILS_ENV=production bin/rails assets:precompile

######
FROM build AS test

RUN apt-get update -qq \
  && apt-get install --no-install-recommends -y chromium fonts-dejavu-core \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives

ENV RAILS_ENV=test \
    BROWSER_PATH=/usr/bin/chromium

CMD ["bundle", "exec", "rspec"]

######
FROM base

LABEL org.opencontainers.image.source="https://github.com/feduxorg/www_test_server" \
      org.opencontainers.image.description="HTTP proxy test server"

ARG RAILS_ENV=production
ENV RAILS_ENV="${RAILS_ENV}" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_WITHOUT="development:test" \
    RAILS_LOG_TO_STDOUT="1" \
    DEFAULT_MAIL_URL_HOST="http://localhost:3000" \
    DATABASE_URL="sqlite3:/db/production.sqlite3?timeout=10000" \
    STORAGE_PATH="/db/storage" \
    CLAMAV_CLAMD_TCP_SOCKET="3310" \
    CLAMAV_CLAMD_TCP_ADDRESS="clamav-1" \
    LOGIN_VIA_SSL="false" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so"

RUN ln -sf /usr/lib/*-linux-gnu/libjemalloc.so.2 /usr/local/lib/libjemalloc.so \
  && apt-get update -qq \
  && apt-get install --no-install-recommends -y clamdscan \
  && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives \
  && groupadd --system --gid 1000 app \
  && useradd app --uid 1000 --gid 1000 --create-home --shell /bin/bash \
  && mkdir -p /db/storage && chown -R app:app /db

COPY --from=build "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --from=build --chown=app:app /srv/app /srv/app
COPY docker/latest/root /

RUN chmod 0755 /usr/local/bin/wait-for-it /srv/app/bin/* \
  && chown -R app:app /etc/clamav \
  && echo "Build on $(date '+%Y-%m-%d %H:%M:%S')" > /release.txt \
  && mkdir -p /srv/app/tmp /srv/app/log && chown -R app:app /srv/app/tmp /srv/app/log

USER 1000:1000

VOLUME ["/db"]
EXPOSE 3000

ENTRYPOINT ["/usr/bin/dumb-init", "--", "/srv/app/bin/docker-entrypoint"]
CMD ["./bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
