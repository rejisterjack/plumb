# Contributing to Plumb

Start with a [bug](https://github.com/rejisterjack/plumb/issues/new?template=bug_report.yml), [feature proposal](https://github.com/rejisterjack/plumb/issues/new?template=feature_request.yml) or [documentation correction](https://github.com/rejisterjack/plumb/issues/new?template=documentation.yml). Small fixes can go straight to a pull request. For a public interface or storage change, discuss the compatibility plan first.

Read the [code of conduct](CODE_OF_CONDUCT.md). Send suspected vulnerabilities through the [private channel](https://github.com/rejisterjack/plumb/security/advisories/new).

## Find the right code

| Path | Responsibility |
| --- | --- |
| [`internal/relay`](internal/relay) | Path ownership and ingress |
| [`internal/tunnel`](internal/tunnel) | Forwarding and replay |
| [`internal/buffer`](internal/buffer) | Recent request history |
| [`internal/protocol`](internal/protocol) | Wire messages |
| [`web`](web) | Static guide |

[Testing and container smoke](TESTING.md) · [Relay setup](README.md#deploy-the-relay)

## Work locally

Fork the repository, clone your fork and create a topic branch from the current `dev` branch. Use `git fetch upstream dev` after adding `https://github.com/rejisterjack/plumb.git` as the upstream remote. Keep generated builds, real data and credentials out of the diff.

Go 1.27.4 or later. Add Python 3 and Docker for the loopback smoke test.

```sh
go vet ./...
go test -race -count=1 ./...
go build ./...
```

See the [verification guide](docs/status/RELEASE_VERIFICATION.md) for integration prerequisites and additional checks. For documentation changes, run the edited examples with synthetic inputs and follow the changed links.

## Test the change

Send one event online and one offline. Verify the response, original bytes, signature header, query string and replay order. Include both replay modes when changing the protocol.

## Submit for review

1. Run `git diff --check` and inspect the staged files with `git diff --cached`.
2. Open a focused pull request against `dev`. Include the previous behavior, the new result and the commands you ran. State which checks still need another environment.
3. Explain how existing users can upgrade and roll back changes to configuration, data or public interfaces. Update the [changelog](CHANGELOG.md) for user-visible behavior.

Keep changes under the existing project license, [MIT](LICENSE). Maintainers handle promotion to `main` and publication.
