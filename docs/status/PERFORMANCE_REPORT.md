# Plumb performance report

Local run on macOS arm64, 30 December 2026. Tested commit `894e74fcfa35f299223be578e8b043274c52c231`.

Parallel 4 KiB writes and five-entry replay snapshots with header copying.

| Operation | Samples in ns per operation | Median in ns |
| --- | --- | --- |
| `BenchmarkReplayFive` | 17874.0, 18897.0, 14835.0 | 17874.0 |

## Repeat and extend

Run `scripts/verify-release.sh performance` from a clean checkout. Archive the machine details and raw output. Repeat three times on an otherwise idle host using the same inputs and a known good revision. These local measurements include shared-machine effects. They do not establish production capacity.

## Sustained workload still required

Keep several paths active while cycling tunnel connections, five-slot buffer wraparound and slow local callbacks. Match headers, body bytes and replay order per path. Record disconnect counts and goroutine growth after drain.

Use disposable data. Record a cold baseline, warm up for five minutes and run for 60 minutes at the expected peak rate. Then ramp to twice that rate in a controlled environment and drain. Capture throughput, error counts, p50, p95 and p99 latency, CPU, memory and queue depth where applicable every minute. Compare steady state and recovery with the baseline. Stop on an integrity failure, growing backlog that fails to drain or a breached service objective. Record the workload, threshold, decision and raw trace for each supported platform.

[Release checklist](RELEASE_CHECKLIST.md) · [Production readiness](PRODUCTION_READINESS.md)
