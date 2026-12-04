# Network analytics

## Alert severity
```spl
index=nids_suricata event_type=alert | stats count by alert.severity | sort alert.severity
```
## Top signatures
```spl
index=nids_suricata event_type=alert | stats count by alert.signature | sort - count | head 10
```
## Source addresses
```spl
index=nids_suricata event_type=alert | stats count by src_ip | sort - count | head 10
```
## Services and protocols
```spl
index=nids_zeek source="*/conn.log" | eval service=coalesce(service,"unknown") | stats count by service proto | sort - count
```
## Failed connections
```spl
index=nids_zeek source="*/conn.log" conn_state IN ("S0","REJ") | stats count as failed_connections by id.orig_h id.resp_h | sort - failed_connections
```
