# Cross-source correlation

## Reconnaissance followed by failed authentication

This example requires a Suricata scan match and a subsequent Wazuh authentication failure from the same source within ten minutes. It uses a time-ordered stream rather than fixed bucket boundaries.

```spl
(index=nids_suricata event_type=alert alert.signature_id=1000001)
OR (index=hids_wazuh rule.groups=authentication_failed)
| eval attacker_ip=coalesce(src_ip,'data.srcip')
| where isnotnull(attacker_ip)
| eval scan_time=if(index="nids_suricata",_time,null())
| sort 0 attacker_ip _time
| streamstats current=f last(scan_time) as prior_scan by attacker_ip
| where index="hids_wazuh" AND isnotnull(prior_scan) AND _time-prior_scan<=600
| eval delay_seconds=_time-prior_scan
| table _time attacker_ip agent.name rule.id prior_scan delay_seconds
```

Use a bounded search interval, allow for ingestion delay and inspect raw events. Agent IP is the monitored endpoint, not the attack source. Shared IP or temporal proximity is not proof of causal linkage.

For web-to-FIM correlation, normalize the web destination to the target asset identity and compare the event window with file-change evidence; FIM does not necessarily include a remote source IP.
