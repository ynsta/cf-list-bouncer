# cf-list-bouncer: a thin layer, behaviour lives in scripts/ and the Go toolchain.
# Arguments reach commands as "$@" (positional arguments), never interpolated.
set positional-arguments

# List recipes
default:
    @{{quote(just_executable())}} --justfile {{quote(justfile())}} --list

# Race tests, lint, docs check, public-repo guard, justfile contract
test:
    go test -race ./...
    golangci-lint run ./...
    scripts/check-docs.sh
    scripts/check-public.sh --all
    scripts/check-justfile.sh

# Build the image locally with ko (needs docker): ko.local:<sha12>[-dirty]
build:
    #!/usr/bin/env bash
    set -euo pipefail
    tag="$(scripts/build-tag.sh)"
    VERSION="$tag" KO_DOCKER_REPO=ko.local ko build --local --bare --platform=linux/amd64 --tags "$tag" ./cmd/cf-list-bouncer
