# hermes-operator

Our own build of [hermes-operator](https://github.com/stubbi/hermes-operator)
v0.1.20, the operator behind the `HermesInstance` resources on `ocp`. The
upstream organization `paperclipinc` and its published images are gone, and no
release image exists at the project's new home. Published as
`ghcr.io/igou-io/hermes-operator`.

## What is in here

`api/`, `cmd/`, `internal/`, `config/crd/` and `LICENSE` are unchanged copies of
upstream tag `v0.1.20` (commit `4c726aed16502e8dc23980c04b3780cb69a92e08`). Only
`go.mod` and `go.sum` differ: they move vulnerable modules to fixed versions.
List every local source change here.

The CRDs in `config/crd/` are only used by the tests. The cluster gets its CRDs
from the chart in `igou-openshift/applications/hermes-operator/chart`, which must
stay on the same operator version.

## How CVEs get fixed

| Where the CVE is | What happens |
|---|---|
| Go itself | Renovate updates the `go-toolset` image as soon as Red Hat publishes it |
| A Go module | Renovate updates all modules weekly, and a GitHub alert opens a PR at once |
| The operator's code | Edit the source here and open a PR |

The image holds only the operator, a CA bundle and the license, so there are no
OS packages to patch. Every build runs the full upstream test suite, including
the controller tests against a real kube-apiserver, before it can merge. Merging
publishes the image, and Renovate then updates the pin in `igou-openshift`.

The Kubernetes libraries stay on 0.36 (`allowedVersions` in `renovate.json`).

## Check it locally

```bash
podman build --build-arg TARGETARCH=amd64 -t hermes-operator:test .
```

To scan for known vulnerabilities, run
`go run golang.org/x/vuln/cmd/govulncheck@latest ./...` in this directory.

## Move to a newer upstream version

Replace the copied directories with those of the new tag, run `go mod tidy`,
re-apply any local changes listed above, raise the `allowedVersions` limits if
upstream did, and update the chart in `igou-openshift` in the same rollout.
