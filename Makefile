.PHONY: all build test dev-setup run deploy

all: build

# Production image feduxorg/www_test_server:latest
build:
	bin/docker/build

# Full RSpec suite in the `test` stage of the production Dockerfile
test:
	bin/docker/test

# Development toolbox image + gems (then: bin/docker/dev bundle exec rspec)
dev-setup:
	REBUILD=1 bin/docker/dev bundle install

run:
	bin/docker/run

# Pushes to the public registry - only on explicit request
deploy:
	bin/docker/deploy
