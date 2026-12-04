# Detection catalog

The following searches use Splunk JSON field extraction. Verify actual field names, timestamp parsing and search windows against your data before operational use.

- [Network analytics](network.spl.md)
- [Endpoint analytics](endpoint.spl.md)
- [Hybrid correlation](correlation.spl.md)
- [Scheduled alert definitions](scheduled-alerts.md)

Suricata severity 1 is highest; Wazuh severity increases with rule level. An alert is evidence of a rule match, not proof of compromise.
