# Plumb implementation plan

2026-12-30 · dev · baseline `c95d144`

8 tasks · Core 2, Workflow 3, Release 3 · M 5, L 1, S 2

Relay 2, CLI 3, Packaging 1, Website 1, Hosting 1

Every local task shares this verification gate. Pass `go mod verify`, `go vet ./...`, `staticcheck ./...`, `actionlint`, `go test -race -count=1 ./...`, `go build .`, `govulncheck ./...`.


## Core

### plumb-01 · Authenticate tunnels and isolate callback paths

Relay · feature · M · Dependencies none

`internal/relay/auth.go`, `internal/relay/server.go`, `internal/relay/server_test.go`

- [x] Reject missing credentials and keep concurrent paths isolated.

### plumb-02 · Bound history and snapshot requests in order

Relay · fix · M · Dependencies none

`internal/buffer/ring.go`, `internal/buffer/ring_test.go`

- [x] Keep newest requests on wraparound and preserve the replay snapshot when the ring changes.

## Workflow

### plumb-03 · Forward callbacks with path and headers intact

CLI · fix · M · Dependencies plumb-01

`internal/tunnel/forward.go`, `internal/httpheader/headers.go`, `internal/tunnel/forward_test.go`

- [x] Preserve trailing slash, escaped query, signature and callback response. Strip connection-specific headers.

### plumb-04 · Stream large histories through both replay modes

CLI · fix · L · Dependencies plumb-01, plumb-02, plumb-03

`internal/protocol/protocol.go`, `internal/relay/ws.go`, `internal/tunnel/client.go`, `internal/tunnel/replay.go`, `internal/relay/server_test.go`

- [x] Replay three 1.5 MB events in order without exceeding a frame limit or losing live traffic.

### plumb-05 · Protect the control path and display payloads

CLI · fix · S · Dependencies plumb-03

`internal/tunnel/control.go`, `internal/tunnel/log.go`, `internal/tunnel/log_test.go`

- [x] Reject an existing regular file at the socket location. Show callback headers and body in terminal output.

## Release

### plumb-06 · Verify CLI installation and the relay container

Packaging · test · M · Dependencies plumb-04, plumb-05

`scripts/smoke.py`, `Dockerfile`, `.github/workflows/ci.yml`, `TESTING.md`, `.goreleaser.yaml`

- [x] Run the loopback smoke including socket replay and disconnected buffering. Build the six CLI targets. Confirm the snapshot version is distinguishable from a release.

### plumb-07 · Check the connection guide on narrow screens

Website · fix · S · Dependencies plumb-01

`web/index.html`, `web/styles.css`

- [x] Keep anchored instructions visible, explain token and path reuse, and respect reduced motion.

### plumb-08 · Restore the public site

Hosting · infra · M · Dependencies plumb-01, plumb-02, plumb-03, plumb-04, plumb-05, plumb-06, plumb-07

`README.md`

- [ ] Verify the guide loads over HTTPS, deploy a token-protected relay, run the README provider test with a disposable event, and verify delivery and replay at the same path after reconnect.

## Master ordered task list

1. Relay · Authenticate tunnels and isolate callback paths · `internal/relay/auth.go`, `internal/relay/server.go`, `internal/relay/server_test.go` · Depends on none · Reject missing credentials and keep concurrent paths isolated.
2. Relay · Bound history and snapshot requests in order · `internal/buffer/ring.go`, `internal/buffer/ring_test.go` · Depends on none · Keep newest requests on wraparound and preserve the replay snapshot when the ring changes.
3. CLI · Forward callbacks with path and headers intact · `internal/tunnel/forward.go`, `internal/httpheader/headers.go`, `internal/tunnel/forward_test.go` · Depends on plumb-01 · Preserve trailing slash, escaped query, signature and callback response. Strip connection-specific headers.
4. CLI · Stream large histories through both replay modes · `internal/protocol/protocol.go`, `internal/relay/ws.go`, `internal/tunnel/client.go`, `internal/tunnel/replay.go`, `internal/relay/server_test.go` · Depends on plumb-01, plumb-02, plumb-03 · Replay three 1.5 MB events in order without exceeding a frame limit or losing live traffic.
5. CLI · Protect the control path and display payloads · `internal/tunnel/control.go`, `internal/tunnel/log.go`, `internal/tunnel/log_test.go` · Depends on plumb-03 · Reject an existing regular file at the socket location. Show callback headers and body in terminal output.
6. Packaging · Verify CLI installation and the relay container · `scripts/smoke.py`, `Dockerfile`, `.github/workflows/ci.yml`, `TESTING.md`, `.goreleaser.yaml` · Depends on plumb-04, plumb-05 · Run the loopback smoke including socket replay and disconnected buffering. Build the six CLI targets. Confirm the snapshot version is distinguishable from a release.
7. Website · Check the connection guide on narrow screens · `web/index.html`, `web/styles.css` · Depends on plumb-01 · Keep anchored instructions visible, explain token and path reuse, and respect reduced motion.
8. Hosting · Restore the public site · `README.md` · Depends on plumb-01, plumb-02, plumb-03, plumb-04, plumb-05, plumb-06, plumb-07 · Verify the guide loads over HTTPS, deploy a token-protected relay, run the README provider test with a disposable event, and verify delivery and replay at the same path after reconnect.

## Parallel work

The guide and callback tests can proceed alongside relay work. Both replay modes require matching protocol support.

## Assumptions and risks

- The buffer is process memory. A local signature fixture cannot verify a Stripe account, a hosted HTTPS URL or handling after provider retries. The control socket smoke ran on macOS.
- Local tests use synthetic data. No public deployment, registry publication or live provider write was attempted.
- The README and product success criteria define scope. Core, Workflow and Release are dependency groups for this audit. They are not named milestones from the original vision.
