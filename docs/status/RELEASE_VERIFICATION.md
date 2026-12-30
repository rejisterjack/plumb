# Plumb release verification

2026-12-30 · dev · baseline `c95d144`

**Public release blocked.** The public URL returned DEPLOYMENT_DISABLED. Restore hosting and deploy the reviewed revision, then repeat the public check.

## Local checks and public probe

- Passed `go mod verify`, `go vet ./...`, `staticcheck ./...`, `actionlint`, `go test -race -count=1 ./...`, `go build .`, `govulncheck ./...`. 56 top-level Go tests passed with no skips. No reachable vulnerabilities reported by govulncheck.
- `GOBIN=<temporary-bin> go install .` and `plumb version` passed. `docker build -t plumb:smoke .` succeeded.
- `python3 scripts/smoke.py <binary> <image>` passed with a fresh token, isolated HOME and loopback ports. Received the original signature fixture, body and repeated query parameters, returned 202 live, then confirmed control replay, offline 200 buffering and one-shot replay.
- Chrome found all nine link targets and loaded the stylesheet and favicon without overflow. External link destinations were inspected only.
- Cross-compiled the CLI for Darwin, Linux and Windows on amd64 and arm64 with CGO_ENABLED=0. Only the host binary was exercised natively. Browser checks used Chrome at 1440×900, 360×720 and 320×720.
- GoReleaser 2.20.7 passed `goreleaser check` and `goreleaser release --snapshot --skip=publish` in a temporary clone. All six archives passed `shasum -a 256 -c checksums.txt`. The first binary displayed the previous tag. Changing the version template to include the snapshot suffix produced `plumb v0.1.2-SNAPSHOT-1d205b6` on macOS arm64.
- Anonymous HEAD https://github.com/rejisterjack/plumb returned HTTP 200. This verifies repository visibility only.
- `curl -sS -D - -o /dev/null https://plumb.rejisterjack.com/ → HTTP 402, x-vercel-error DEPLOYMENT_DISABLED`

## Outstanding acceptance

Verify the guide loads over HTTPS, deploy a token-protected relay, run the README provider test with a disposable event, and verify delivery and replay at the same path after reconnect.

- The buffer is process memory. A local signature fixture cannot verify a Stripe account, a hosted HTTPS URL or handling after provider retries. The control socket smoke ran on macOS.
- Local tests use synthetic data. No public deployment, registry publication or live provider write was attempted.
- The README and product success criteria define scope. Core, Workflow and Release are dependency groups for this audit. They are not named milestones from the original vision.

[Feature evidence](PROJECT_STATUS_REPORT.md) · [Task list](IMPLEMENTATION_PLAN.md)

## Latest release evidence

[Production readiness](PRODUCTION_READINESS.md) · [Feature matrix](FEATURE_TEST_MATRIX.md) · [Release checklist](RELEASE_CHECKLIST.md)
