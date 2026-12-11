# Development/test toolbox: Ruby + build deps + Chromium. Source and gems are
# mounted at runtime by bin/docker/dev, so this image rarely needs rebuilding.
ARG RUBY_VERSION=4.0.10
FROM ruby:${RUBY_VERSION}

RUN apt-get update -qq \
  && apt-get install --no-install-recommends -y \
       build-essential chromium file fonts-dejavu-core libpq-dev libsqlite3-dev libyaml-dev pkg-config \
  && rm -rf /var/lib/apt/lists/*

ENV BUNDLE_PATH=/usr/local/bundle \
    BROWSER_PATH=/usr/bin/chromium

WORKDIR /srv/app

# Run as the host's typical uid so files written into the mounted ./src stay
# owned by the developer; the bundle volume inherits this ownership.
RUN groupadd --gid 1000 dev && useradd --uid 1000 --gid 1000 --create-home dev \
  && mkdir -p /usr/local/bundle && chown -R 1000:1000 /usr/local/bundle
USER 1000:1000
