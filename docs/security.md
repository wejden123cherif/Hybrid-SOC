# Security and publication controls

- Keep the vulnerable application and test traffic confined to VMnet2; remove NAT before experiments.
- Restrict management access, enrollment and API ports to authorized hosts; use secure credential management and TLS in production.
- Do not forward or publish credentials, registration keys, raw authentication logs, private keys, or complete VM images.
- Review all secret-bearing files before enabling FIM content reporting; the nodiff examples are not exhaustive. Prefer hash-only monitoring where sensitivity is uncertain.
- Use least-privilege ACLs for the forwarder and check after log rotation.
- Review screenshots manually; redact account names, secrets and unrelated personal data.
- Use snapshots and authorized, non-destructive test procedures; no public target testing.
