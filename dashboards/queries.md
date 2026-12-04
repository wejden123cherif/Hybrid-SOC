# Additional dashboard queries

## NIDS time series
```spl
index=nids_suricata event_type=alert | timechart span=5m count by alert.severity
```
## Zeek HTTP and notices
```spl
index=nids_zeek (source="*/http.log" OR source="*/notice.log") | table _time source id.orig_h id.resp_h uri status_code note msg
```
## Unified critical alert counts
```spl
(index=nids_suricata event_type=alert alert.severity=1) OR (index=hids_wazuh rule.level>=12) | stats count by index
```
## Unified timeline
```spl
(index=nids_suricata event_type=alert) OR index=hids_wazuh OR (index=nids_zeek source="*/notice.log") | timechart span=5m count by index
```
Other panels use the [detection catalog](../detections/README.md).
