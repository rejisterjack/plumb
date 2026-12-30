# Getting help with Plumb

Start with the [setup guide](README.md#quickstart). [Testing and container smoke](TESTING.md) · [Relay setup](README.md#deploy-the-relay)

## Choose a channel

| Situation | Where to go |
| --- | --- |
| Setup question | Search [open and closed issues](https://github.com/rejisterjack/plumb/issues?q=is%3Aissue) or [ask a question](https://github.com/rejisterjack/plumb/issues/new?template=question.yml). |
| Missing instructions | [Report a documentation issue](https://github.com/rejisterjack/plumb/issues/new?template=documentation.yml) with the affected page and step. |
| Reproducible failure | [File a bug report](https://github.com/rejisterjack/plumb/issues/new?template=bug_report.yml) with a version and a small example. |
| Missing behavior | [Request a feature](https://github.com/rejisterjack/plumb/issues/new?template=feature_request.yml) and explain how to test it. |
| Possible security issue | [Report it privately](https://github.com/rejisterjack/plumb/security/advisories/new). See the [security policy](SECURITY.md). |

## Prepare an example

List client and relay versions, callback path shape, payload size and HTTP status. Say whether the tunnel was connected, reconnecting or offline.

Use separate test data. Remove relay tokens, actual webhook URLs, signatures, request bodies and identifying headers. Review screenshots, terminal history and file names before posting.

The [verification record](docs/status/RELEASE_VERIFICATION.md) distinguishes local checks from hosted services. For a self-hosted outage, check the installed revision and deployment logs with your operator before sharing a sanitized reproduction.
