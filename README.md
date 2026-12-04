# Hybrid Security Operations Center

**Network intrusion detection · Endpoint security · SIEM engineering**

A hands-on SOC engineering laboratory built on four VMware virtual machines. The design brings together network telemetry, host security events and centralized analytics within a segmented, resource-constrained environment.

## Architecture

![Graphical architecture of the four-VM Hybrid SOC](architecture/hybrid-soc-architecture.svg)

*Four-VM SOC design: isolated monitored segment, combined NIDS/HIDS sensor, and centralized SIEM and visualization.*

### Logical data flow

```mermaid
flowchart LR
  subgraph MON["Monitored network — 192.168.10.0/24"]
    K["Kali · .10"] --> T["Ubuntu / DVWA · .20"]
  end
  subgraph SENSOR["Detection server — 192.168.123.11"]
    N["Suricata + Zeek"] --> F["Universal Forwarder"]
    W["Wazuh Manager"] --> F
  end
  K -. passive capture .-> N
  T -. passive capture .-> N
  T -->|"Agent events · 1514/TCP"| W
  F -->|"9997/TCP"| S["Splunk Enterprise · 192.168.123.30"]
  S --> G["Grafana visualization"]
```

*Diagram represents the target architecture.*

## Engineering highlights

- Dedicated management and monitored networks; an unnumbered passive capture interface.
- Custom Suricata signatures and a Zeek failed-connection notice policy.
- Centralized JSON ingestion into separate Splunk indexes.
- Wazuh Manager and authenticated remote agent; real-time FIM for system and web directories.
- Detection-oriented SPL searches, scheduled alert definitions and cross-source correlation design.
- Resource-aware consolidation of detection components on a 16 GB physical host.

## Technology stack

| Layer | Components |
|---|---|
| Virtualization | VMware Workstation |
| Endpoints | Ubuntu 24.04, Kali Linux, Apache, DVWA |
| Network security | Suricata 7.0.3, Zeek 8.0 |
| Host security | Wazuh 4.14.11 |
| SIEM | Splunk Enterprise and Universal Forwarder 10.4.3 |
| Visualization design | Grafana |
| Infrastructure | Chrony, systemd, Linux networking |

## Implementation highlights in screenshots

### Centralized network telemetry — Splunk

![Splunk search showing 10,885 events across the Suricata and Zeek indexes](evidence/splunk/centralized-nids-ingestion.png)

A recorded ingestion check returned 3,999 Suricata events and 6,886 Zeek events, both extracted as JSON. These counts include ordinary telemetry, not just security alerts.

### Endpoint monitoring — Wazuh

![Wazuh Manager lists the registered Target agent as active](evidence/wazuh/agent-enrollment.png)

The manager reports the local identity 000 and remote agent 001 (target-server), with an initial integrity scan completed.

See the [implementation evidence gallery](evidence/README.md) for protocol telemetry, alert configuration, service availability and clock synchronization.

## Explore the repository

| Section | Contents |
|---|---|
| [Architecture](docs/architecture.md) | Addressing, network boundaries, telemetry flow |
| [Configuration library](configs/README.md) | Network, Suricata, Zeek, Wazuh, Splunk and systemd examples |
| [Detection catalog](detections/README.md) | SPL, alert schedules and correlation logic |
| [Deployment guide](docs/deployment.md) | Ordered build and verification procedures |
| [Visualization](dashboards/README.md) | Dashboard design and datasource contract |
| [Engineering notes](docs/troubleshooting.md) | Real troubleshooting and design decisions |
| [Validation methodology](experiments/README.md) | Controlled tests and evidence collection |
| [Implementation evidence](evidence/README.md) | Recorded operational checks |

## Scope

Configuration files are sanitized, reproducible reference examples reconstructed from the lab. The repository also includes design templates for extending the implementation. All testing belongs on authorized, isolated systems. No production credentials or raw sensitive telemetry are distributed.
