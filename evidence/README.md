# Implementation evidence

The following observations were recorded during the lab build on 28 November 2026. These are summarized operational checks, not simulated attack results.

| Check | Recorded observation |
|---|---|
| Suricata rule validation | 53,544 rules loaded; zero failed |
| Passive capture | 18 packets observed in a peer traffic check, zero drops reported |
| NIDS ingestion | Both nids_suricata and nids_zeek returned events in Splunk |
| Manager status | Wazuh, Suricata, Zeek, SplunkForwarder and Chrony active |
| Manager listeners | TCP 1514, 1515 and 55000 |
| Agent enrollment | ID 001 target-server Active; ID 000 Manager local |
| Remote alert | Rule 5501, level 3, SSH PAM session opened, agent 001, manager nids-server |
| Initial endpoint FIM | 19:23:44 to 19:24:16 UTC |
| Real-time FIM | Both /etc and /var/www/html registered at 21:23:28 UTC with report_changes |

## Selected screenshots

### Network sensor and clock

![Service status and Chrony tracking](network/sensor-services-and-clock.png)

Suricata, Zeek, Chrony and the capture preparation service are active and enabled. The selected local time source is Target.

### Zeek protocol telemetry

![Zeek HTTP and connection records](zeek/http-and-connection-telemetry.png)

A normal HTTP HEAD request and its connection record share the same Zeek UID. Source and destination are the Kali and Target addresses; HTTP status 302 records the redirect. This is passive protocol visibility, not an attack detection result.

### Centralized Splunk ingestion

![Two NIDS indexes with JSON event counts](splunk/centralized-nids-ingestion.png)

The selected search records 10,885 events: 3,999 from Suricata and 6,886 from Zeek. These are point-in-time event counts, not malicious-event counts.

### Scheduled web alert

![Splunk scheduled web attack alert configuration](splunk/web-alert-configuration.png)

The alert is configured and enabled for local Suricata rules 1000002 and 1000003. The screenshot shows no triggered events at capture time.

### Wazuh manager

![Wazuh process status and listening ports](wazuh/manager-processes-and-ports.png)

Essential manager processes and TCP listeners are operational. The disabled Indexer connector and enabled scanner settings are configuration evidence, not CVE assessment evidence.

### Wazuh endpoint enrollment

![Remote agent status and initial scan times](wazuh/agent-enrollment.png)

Agent 001 is active, with a completed Syscheck baseline scan. This confirms enrollment and baseline monitoring, rather than attack detection efficacy.

The gallery is a curated subset of the original lab screenshots. It excludes images with unnecessary browser or desktop context.
