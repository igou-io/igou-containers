#!/usr/bin/env bash
set -euo pipefail
# The manager needs a cluster to run, so check that the binary starts and that
# the CA bundle (used for registry lookups by auto-update) is in the image.
# No `grep -q` in pipes: it exits early and pipefail then reports the writer.
image="${1:?Pass the image reference to test}"
docker run --rm --read-only --network none "$image" --help 2>&1 | grep -- -metrics-secure > /dev/null
id="$(docker create "$image")"
trap 'docker rm "$id" >/dev/null' EXIT
docker cp "$id:/etc/ssl/certs/ca-certificates.crt" - | tar -xO | grep 'BEGIN CERTIFICATE' > /dev/null
