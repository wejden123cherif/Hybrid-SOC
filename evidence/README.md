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

The source screenshot collection is maintained separately. Screenshots must be individually reviewed and sanitized before public inclusion.
