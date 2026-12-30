# Plumb feature verification

Local run on macOS arm64, 30 December 2026. Tested commit `894e74fcfa35f299223be578e8b043274c52c231`.

The matrix covers 8 historical features and 8 implementation tasks. 7 rows have local evidence, 0 need additional review and 1 need external verification.

Use the row IDs with [the JSON index](feature-test-matrix.json). Source pointers are zero-based JSON indices in [the audit](project-status.json). Each row links to a relevant suite, implementation check or manual inspection target. A shared suite can cover several rows. Passing it does not establish all feature acceptance criteria.

## Feature index

| ID | Feature | Task IDs | Implementation sample | Test or inspection | Review |
| --- | --- | --- | --- | --- | --- |
| plumb-001 | Authenticate tunnels and isolate callback paths | plumb-01 | [`internal/relay/auth.go`](../../internal/relay/auth.go), [`internal/relay/server.go`](../../internal/relay/server.go) | [`internal/relay/auth_test.go`](../../internal/relay/auth_test.go), [`internal/relay/path_test.go`](../../internal/relay/path_test.go) | local evidence |
| plumb-002 | Bound history and snapshot requests in order | plumb-02 | [`internal/buffer/ring.go`](../../internal/buffer/ring.go) | [`internal/buffer/replay_test.go`](../../internal/buffer/replay_test.go), [`internal/buffer/ring_test.go`](../../internal/buffer/ring_test.go) | local evidence |
| plumb-003 | Forward callbacks with path and headers intact | plumb-03 | [`internal/tunnel/forward.go`](../../internal/tunnel/forward.go), [`internal/httpheader/headers.go`](../../internal/httpheader/headers.go) | [`internal/tunnel/forward_test.go`](../../internal/tunnel/forward_test.go), [`internal/relay/server_test.go`](../../internal/relay/server_test.go), [`scripts/smoke.py`](../../scripts/smoke.py) | local evidence |
| plumb-004 | Stream large histories through both replay modes | plumb-04 | [`internal/protocol/protocol.go`](../../internal/protocol/protocol.go), [`internal/relay/ws.go`](../../internal/relay/ws.go) | [`internal/protocol/protocol_test.go`](../../internal/protocol/protocol_test.go), [`internal/relay/server_test.go`](../../internal/relay/server_test.go) | local evidence |
| plumb-005 | Protect the control path and display payloads | plumb-05 | [`internal/tunnel/control.go`](../../internal/tunnel/control.go), [`internal/tunnel/log.go`](../../internal/tunnel/log.go) | [`internal/relay/server_test.go`](../../internal/relay/server_test.go), [`scripts/smoke.py`](../../scripts/smoke.py) | local evidence |
| plumb-006 | Verify CLI installation and the relay container | plumb-06 | [`Dockerfile`](../../Dockerfile), [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) | [`internal/cli/cli_test.go`](../../internal/cli/cli_test.go), [`scripts/verify-release.sh`](../../scripts/verify-release.sh) | local evidence |
| plumb-007 | Check the connection guide on narrow screens | plumb-07 | [`web/index.html`](../../web/index.html), [`web/styles.css`](../../web/styles.css) | [`web/index.html`](../../web/index.html), [`scripts/check-guide.cjs`](../../scripts/check-guide.cjs) | local evidence |
| plumb-008 | Restore the public site | plumb-08 | [`README.md`](../../README.md) | [`scripts/smoke.py`](../../scripts/smoke.py) | external required |

## Task cross-reference

Use [the plan](IMPLEMENTATION_PLAN.md) for ordering and acceptance criteria. Inferred work is mapped to its affected features. For results, read [the verification notes](RELEASE_VERIFICATION.md) and [Production readiness](PRODUCTION_READINESS.md).

| Task | Deliverable | Related features |
| --- | --- | --- |
| plumb-01 | Authenticate tunnels and isolate callback paths | plumb-001 |
| plumb-02 | Bound history and snapshot requests in order | plumb-002 |
| plumb-03 | Forward callbacks with path and headers intact | plumb-003 |
| plumb-04 | Stream large histories through both replay modes | plumb-004 |
| plumb-05 | Protect the control path and display payloads | plumb-005 |
| plumb-06 | Verify CLI installation and the relay container | plumb-006 |
| plumb-07 | Check the connection guide on narrow screens | plumb-007 |
| plumb-08 | Restore the public site | plumb-008 |
