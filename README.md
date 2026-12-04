# Hybrid Security Operations Center

**Network detection · Endpoint monitoring · Security analytics**

A resource-conscious SOC engineering laboratory integrating Suricata, Zeek, Wazuh and Splunk on four VMware virtual machines, with Grafana as the planned visualization layer.

## Architecture

```mermaid
flowchart TD
  K[Kali Linux] -->|Isolated monitored network| T[Ubuntu Target / DVWA]
  K -. Passive observation .-> N[Suricata and Zeek]
  T -. Passive observation .-> N
  T -->|Wazuh Agent TCP 1514| W[Wazuh Manager]
  subgraph Sensor[Combined NIDS / HIDS server]
    N --> F[Universal Forwarder]
    W -. Planned alert forwarding .-> F
  end
  F -->|TCP 9997| S[Splunk Enterprise]
  S -. Planned datasource .-> G[Grafana]
```

## Implementation status

| Component | Evidence status |
|---|---|
| Network segmentation and passive capture | Validated |
| Suricata and Zeek | Running; custom detections configured |
| Splunk NIDS ingestion | Validated |
| Wazuh Manager and remote agent | Validated |
| Real-time FIM | Configuration validated |
| HIDS forwarding, hybrid correlation and Grafana | Proposed / awaiting lab validation |
| Combined security experiments | Not yet executed |

This repository documents an authorized educational lab. Configuration examples are reconstructed from implementation records, not a byte-for-byte export of the live machines. No experimental outcomes are fabricated.
