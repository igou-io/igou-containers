#!/usr/bin/env bash
set -euo pipefail
# The manager needs a cluster to run, so check that the binary starts and that
# the CA bundle (used for registry lookups by auto-update) is in the image.
image="${1:?Pass the image reference to test}"
docker run --rm --read-only --network none "$image" --help 2>&1 | grep -q -- -metrics-secure
id="$(docker create "$image")"
trap 'docker rm "$id" >/dev/null' EXIT
docker cp "$id:/etc/ssl/certs/ca-certificates.crt" - | tar -xO | grep -q 'BEGIN CERTIFICATE'
