# Validation methodology

Before testing: disconnect NAT, confirm forwarding disabled and passive capture, synchronize clocks, snapshot VMs, and establish a baseline. Use only the authorized Target.

| Scenario | Expected evidence |
|---|---|
| Controlled network reconnaissance | Suricata SID 1000001; Zeek connection records and possible failed-connection notice |
| Web security test | Suricata custom signature and Zeek HTTP telemetry |
| Controlled unsuccessful SSH login | Wazuh authentication alert with source IP where available |
| Benign file creation and modification | Wazuh FIM event; custom PHP detection for inert test file |
| Authorized temporary test account creation | Wazuh account creation event and integrity change |
| Hybrid scenario | Network and host evidence joined by source or target asset and time |

For each scenario record the exact authorized command, UTC timestamps, event IDs, detection and ingestion latency, source/target, false positives, and cleanup. Use harmless test artifacts, not functional webshells or persistent access mechanisms.

## Results record

| Test ID | Start UTC | Rule / event ID | Alert UTC | Latency | Evidence reference | Cleanup |
|---|---|---|---|---|---|---|
| | | | | | | |

No measured outcomes are implied by this methodology.
