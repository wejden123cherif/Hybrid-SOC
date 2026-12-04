# Scheduled alerts

Recommended interval: every five minutes (`*/5 * * * *`), with a five-minute lookback initially. Trigger when result count exceeds zero, once per search. Review ingestion delay and add overlap plus deduplication when necessary.

| Alert | SPL filter |
|---|---|
| NIDS — Port scan | `index=nids_suricata event_type=alert alert.signature_id=1000001` |
| NIDS — Web attack | `index=nids_suricata event_type=alert alert.signature_id IN (1000002,1000003)` |
| HIDS — Authentication failures | `index=hids_wazuh rule.groups=authentication_failed` |
| HIDS — Critical file changes | `index=hids_wazuh rule.id=100101` |

Select Triggered Alerts as the initial action; do not enable automated blocking without verifying scope and false positives. The HIDS authentication filter can be aggregated by source with a threshold after baseline analysis.
