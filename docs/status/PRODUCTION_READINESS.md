# Plumb production readiness

**Local suite passed. Public release on hold.** Local run on macOS arm64, 30 December 2026. Tested commit `894e74fcfa35f299223be578e8b043274c52c231`.

The homepage returned HTTP 402 with DEPLOYMENT_DISABLED. Verify the project restriction with the hosting provider before promotion.

[Feature matrix](FEATURE_TEST_MATRIX.md) · [Performance](PERFORMANCE_REPORT.md) · [Release checklist](RELEASE_CHECKLIST.md) · [Machine-readable evidence](release-readiness.json)

## Scope

The matrix covers 8 historical features and 8 implementation tasks. 7 rows have local evidence, 0 need additional review and 1 need external verification.

57 Go top-level tests passed under the race detector, with zero test skips. The container scenario exercises live forwarding, replay through a connected socket and replay after disconnection. Chromium verified the local guide at nine widths from 320 to 1920 px.

## Reproduce locally

Go 1.27.5, staticcheck, govulncheck, Docker, GoReleaser v2 and shasum. Install Git, Bash, Python 3 and actionlint. Ensure the required loopback ports are free and provision disposable services only.

Run `scripts/verify-release.sh all` from the repository root at the intended commit. The runner uses committed sources. Check the printed result location, confirm the commit, require a zero exit and inspect each step for skipped cases. Keep raw logs private and redact credentials before sharing evidence.

Run `python3 scripts/check-release-evidence.py` to check references and summary counts. The workflow runs this consistency check after checkout. It does not retest the product or authorize publication.

Use `quick` for rapid feedback, `full` for integration, `release` for packaging or publication checks, `performance` for measurements and `all` for the combined run. See [`scripts/verify-release.sh`](../../scripts/verify-release.sh) for the exact selection. Keep toolchain caches separate from test data and avoid overlapping runs sharing fixed ports.

## Recorded results

Statements 77.8%. Go race profile across all selected packages using `-coverpkg=./...`. Separate subprocesses and browser runs do not contribute.

Full coverage targets, the 60-minute workload and the complete platform matrix remain unproven. Timings below are individual step durations. Zero seconds can mean a sub-second command.

| Step | Seconds | Exit |
| --- | --- | --- |
| `workflows` | 0 | 0 |
| `modules` | 0 | 0 |
| `tidy` | 0 | 0 |
| `vet` | 2 | 0 |
| `unit` | 7 | 0 |
| `static` | 2 | 0 |
| `race` | 13 | 0 |
| `check-skips` | 0 | 0 |
| `coverage` | 2 | 0 |
| `binary` | 1 | 0 |
| `relay-image` | 25 | 0 |
| `relay-smoke` | 2 | 0 |
| `advisory` | 6 | 0 |
| `config` | 0 | 0 |
| `archives` | 16 | 0 |
| `benchmark` | 4 | 0 |

## Local artifact identity

| Local file | SHA-256 |
| --- | --- |
| `plumb_0.1.2-SNAPSHOT-894e74f_darwin_amd64.tar.gz` | `7801d4144cd870bb3ab938a5378898ee05002e28a113d3f2a28a8a7a9e27f1aa` |
| `plumb_0.1.2-SNAPSHOT-894e74f_darwin_arm64.tar.gz` | `af3126185afa4f29469a5f08df5e9fd550088d7152d3ae0d1f9de83960d717ff` |
| `plumb_0.1.2-SNAPSHOT-894e74f_linux_amd64.tar.gz` | `0177938e44fe38238545a54344fe12eee193cfb0d1d2e3652ad1ab85e0df9b5e` |
| `plumb_0.1.2-SNAPSHOT-894e74f_linux_arm64.tar.gz` | `587086b33257b277d73ae9111da3aa67748dcbb5d10789714d9cf9a7b56d1b79` |
| `plumb_0.1.2-SNAPSHOT-894e74f_windows_amd64.zip` | `d2be40333193e44d20e6382d1420880fa739d34d5b376ed5e0c723549fc37ce2` |
| `plumb_0.1.2-SNAPSHOT-894e74f_windows_arm64.zip` | `22fbe22c98e28e485e4c92312fdef6c8621d02e4ffdd65fe0b6faa4a383984a4` |
| `plumb` | `2275c57a9955a2223658ef10c032e2cf25284ec25da1e1c1687c75b9da687cd6` |

## Guide browser checks

A separate browser run checked the local guide at nine widths from 320 to 1920 px. Chromium and WebKit passed the [guide test](../../scripts/check-guide.cjs). An offline Linux Firefox ESR container separately verified one main heading, local anchors and horizontal overflow at the same widths.

Reproduce on a host that supports all three Playwright engines. Use Node 24 and a temporary dependency directory. To test one installed engine, append its name to the last command.

```bash
tools=$(mktemp -d)
npm install --prefix "$tools" --no-save playwright@1.66.1
"$tools/node_modules/.bin/playwright" install chromium firefox webkit
NODE_PATH="$tools/node_modules" node scripts/check-guide.cjs
```

## External checks

| UTC | Read-only GET | HTTP | Provider response |
| --- | --- | --- | --- |
| 2026-12-30T13:21:59+00:00 | https://plumb.rejisterjack.com/ | 402 | x-vercel-error: DEPLOYMENT_DISABLED |

Verify the public HTTPS guide and a token-protected relay. Use a disposable signed provider event and confirm callback bytes and replay after reconnecting at the same path.

## Recovery

Keep the previous CLI and relay image. Drain active connections before switching. The in-memory buffer is lost when the relay process exits.

For earlier results and environment-specific limits see [release verification](RELEASE_VERIFICATION.md). The read-only checks above reflect the last observed public deployment. No publication, migration of live data or release approval follows from a local run.
