# SOC visualization design

The dashboard contract is independent of datasource implementation. Use a Grafana-compatible Splunk connector if licensed and available, or a restricted server-side adapter exposing approved aggregate searches. Never embed a Splunk token in dashboard JSON. The following panel specifications can be mapped to the selected datasource.

| Dashboard | Panel | Visualization | Source |
|---|---|---|---|
| NIDS | Total alerts | Stat | Suricata |
| NIDS | Alerts over time by severity | Time series | Suricata |
| NIDS | Top 10 signatures | Bar chart | Suricata |
| NIDS | Top alert source IPs | Table | Suricata |
| NIDS | Services/protocols | Bar chart | Zeek |
| NIDS | HTTP and notices | Table | Zeek |
| HIDS | Alerts by level | Bar chart | Wazuh |
| HIDS | Alerts by agent | Table | Wazuh |
| HIDS | File changes | Time series | Wazuh |
| HIDS | Authentication failures | Table | Wazuh |
| HIDS | Apache events | Time series | Wazuh |
| Unified | Critical alerts by source | Stat | All |
| Unified | Detection timelines | Time series | All |
| Unified | Shared source IPs | Table | NIDS/HIDS |
| Unified | Correlated incidents | Table | Correlation SPL |

Use dashboard time range, source IP and severity controls, explicit severity normalization, auto refresh and JSON exports after datasource mapping. See [panel query reference](queries.md).
