# Plumb implementation progress

2026-12-30 · dev · baseline `c95d144`

7 local acceptance groups passed. One public check failed. Counts cover the groups below and do not measure feature completeness by percentage.

- plumb-01 · ✅ Done · Reject missing credentials and keep concurrent paths isolated.
- plumb-02 · ✅ Done · Keep newest requests on wraparound and preserve the replay snapshot when the ring changes.
- plumb-03 · ✅ Done · Preserve trailing slash, escaped query, signature and callback response. Strip connection-specific headers.
- plumb-04 · ✅ Done · Replay three 1.5 MB events in order without exceeding a frame limit or losing live traffic.
- plumb-05 · ✅ Done · Reject an existing regular file at the socket location. Show callback headers and body in terminal output.
- plumb-06 · ✅ Done · Run the loopback smoke including socket replay and disconnected buffering. Build the six CLI targets. Confirm the snapshot version is distinguishable from a release.
- plumb-07 · ✅ Done · Keep anchored instructions visible, explain token and path reuse, and respect reduced motion.
- plumb-08 · 🛑 Broken · Verify the guide loads over HTTPS, deploy a token-protected relay, run the README provider test with a disposable event, and verify delivery and replay at the same path after reconnect.

The public URL returned DEPLOYMENT_DISABLED. Restore hosting and deploy the reviewed revision, then repeat the public check. See [verification](RELEASE_VERIFICATION.md).

## Latest release evidence

[Production readiness](PRODUCTION_READINESS.md) · [Feature matrix](FEATURE_TEST_MATRIX.md) · [Release checklist](RELEASE_CHECKLIST.md)
