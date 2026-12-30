# Plumb security policy

[Submit a private vulnerability report](https://github.com/rejisterjack/plumb/security/advisories/new) to the maintainers. Keep the details out of public issues and pull requests while the problem is under review.

## When to report privately

A tunnel receives another path’s callbacks or an unauthorized client can replay buffered events. These are examples of potential security issues. If you are uncertain about the impact, use the private channel.

## What to include

- The affected version or commit, operating environment and relevant settings.
- What access you already had, what you expected and what happened.
- Minimal steps using synthetic data on a system you control, plus any known mitigation.

Exclude relay tokens, actual webhook URLs, signatures, request bodies and identifying headers. If a real credential was exposed, revoke or rotate it and remove the sensitive material from any shared logs.

## Safe operation

Use test payloads and a throwaway signing key. Keep the relay token out of logs, verify signatures at the receiver and expect restarts to clear the memory buffer.

For ordinary defects, use the [support guide](SUPPORT.md). Include the affected release even when you tested the latest commit, so maintainers can assess which versions need attention.
