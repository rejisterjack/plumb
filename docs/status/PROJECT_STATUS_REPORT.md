# Plumb project status

2026-12-30 · dev · baseline `c95d144`

## 1. Project overview

| Area | Implementation |
| --- | --- |
| Product | One self-hosted HTTP relay and a local webhook tunnel with explicit replay |
| Runtime and dependencies | Go 1.27.4 minimum, coder/websocket for full-duplex relay traffic |
| Entry points | main.go → internal/cli/cli.go · relay, connect, replay |

## 2. Folder map

- internal/cli handles arguments, configuration and process lifecycle. internal/relay authenticates paths and bounds requests.
- internal/tunnel manages connections, callback delivery, logs and local control. internal/httpheader filters transport headers.
- internal/buffer holds recent requests. internal/protocol defines WebSocket messages.
- web is the static guide. scripts contains the CLI and container smoke test. .github/workflows handles CI and releases.

## 3. Product phases

### Core

- Authenticate tunnels and isolate callback paths
- Bound history and snapshot requests in order

### Workflow

- Forward callbacks with path and headers intact
- Stream large histories through both replay modes
- Protect the control path and display payloads

### Release

- Verify CLI installation and the relay container
- Check the connection guide on narrow screens
- Restore the public site

## 4. Verification results

- Passed `go mod verify`, `go vet ./...`, `staticcheck ./...`, `actionlint`, `go test -race -count=1 ./...`, `go build .`, `govulncheck ./...`. 56 top-level Go tests passed with no skips. No reachable vulnerabilities reported by govulncheck.
- `GOBIN=<temporary-bin> go install .` and `plumb version` passed. `docker build -t plumb:smoke .` succeeded.
- `python3 scripts/smoke.py <binary> <image>` passed with a fresh token, isolated HOME and loopback ports. Received the original signature fixture, body and repeated query parameters, returned 202 live, then confirmed control replay, offline 200 buffering and one-shot replay.
- Chrome found all nine link targets and loaded the stylesheet and favicon without overflow. External link destinations were inspected only.
- Cross-compiled the CLI for Darwin, Linux and Windows on amd64 and arm64 with CGO_ENABLED=0. Only the host binary was exercised natively. Browser checks used Chrome at 1440×900, 360×720 and 320×720.
- GoReleaser 2.20.7 passed `goreleaser check` and `goreleaser release --snapshot --skip=publish` in a temporary clone. All six archives passed `shasum -a 256 -c checksums.txt`. The first binary displayed the previous tag. Changing the version template to include the snapshot suffix produced `plumb v0.1.2-SNAPSHOT-1d205b6` on macOS arm64.
- Anonymous HEAD https://github.com/rejisterjack/plumb returned HTTP 200. This verifies repository visibility only.
- `curl -sS -D - -o /dev/null https://plumb.rejisterjack.com/ → HTTP 402, x-vercel-error DEPLOYMENT_DISABLED`

## 5. Feature status

| Feature | Phase | Status | Evidence | What's missing |
| --- | --- | --- | --- | --- |
| Authenticate tunnels and isolate callback paths | Core | ✅ Done | `internal/relay/auth.go:11`, `internal/relay/server.go:46`, `internal/relay/server_test.go:25` | Local criteria passed |
| Bound history and snapshot requests in order | Core | ✅ Done | `internal/buffer/ring.go:13`, `internal/buffer/ring_test.go:11` | Local criteria passed |
| Forward callbacks with path and headers intact | Workflow | ✅ Done | `internal/tunnel/forward.go:37`, `internal/httpheader/headers.go:11`, `internal/tunnel/forward_test.go:9` | Local criteria passed |
| Stream large histories through both replay modes | Workflow | ✅ Done | `internal/protocol/protocol.go:18`, `internal/relay/ws.go:16`, `internal/tunnel/client.go:28`, `internal/tunnel/replay.go:15`, `internal/relay/server_test.go:972` | Local criteria passed |
| Protect the control path and display payloads | Workflow | ✅ Done | `internal/tunnel/control.go:20`, `internal/tunnel/log.go:17`, `internal/tunnel/log_test.go:11` | Local criteria passed |
| Verify CLI installation and the relay container | Release | ✅ Done | `scripts/smoke.py:27`, `Dockerfile:1`, `.github/workflows/ci.yml:1`, `TESTING.md:21`, `.goreleaser.yaml:20` | Local criteria passed |
| Check the connection guide on narrow screens | Release | ✅ Done | `web/index.html:99`, `web/styles.css:3` | Local criteria passed |
| Restore the public site | Release | 🛑 Broken | `README.md:7`, `curl -sS -D - -o /dev/null https://plumb.rejisterjack.com/ → HTTP 402, x-vercel-error DEPLOYMENT_DISABLED` | The public URL returned DEPLOYMENT_DISABLED. Restore hosting and deploy the reviewed revision, then repeat the public check. |

## 6. Completion summary

7 local acceptance groups passed. One public check failed. Counts cover the groups below and do not measure feature completeness by percentage.

## 7. Critical path

Authenticate tunnels and isolate callback paths → Bound history and snapshot requests in order → Forward callbacks with path and headers intact → Stream large histories through both replay modes → Protect the control path and display payloads → Verify CLI installation and the relay container → Check the connection guide on narrow screens → Restore the public site

**Blocked** — The public URL returned DEPLOYMENT_DISABLED. Restore hosting and deploy the reviewed revision, then repeat the public check. Verify the guide loads over HTTPS, deploy a token-protected relay, run the README provider test with a disposable event, and verify delivery and replay at the same path after reconnect.

## 8. Assumptions and limitations

- The buffer is process memory. A local signature fixture cannot verify a Stripe account, a hosted HTTPS URL or handling after provider retries. The control socket smoke ran on macOS.
- Local tests use synthetic data. No public deployment, registry publication or live provider write was attempted.
- The README and product success criteria define scope. Core, Workflow and Release are dependency groups for this audit. They are not named milestones from the original vision.
