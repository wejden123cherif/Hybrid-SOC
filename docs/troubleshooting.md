# Engineering notes

| Observed problem | Diagnosis and response |
|---|---|
| Wazuh package download interrupted by SSH disconnect | APT continued in the background. Check process state and dpkg locks; do not delete lock files or terminate active dpkg. |
| Wazuh startup timed out after 45 seconds | Several daemons survived the timeout. Stop them cleanly and use a persistent 300-second systemd startup override. |
| Indexer initialization retries | Manager-only architecture has no native Indexer. The scanner reported incompatible index settings even with index-status disabled. Core HIDS remained operational; CVE output is not established. |
| FIM /etc showed scheduled mode | Duplicate directory declaration overrode real-time settings. Removed /etc from the scheduled list and verified both real-time paths. |
| Spotify P2P broadcast signature | Source matched the Windows VMnet2 adapter. Isolate the monitored segment from the host adapter and preserve historical evidence. |
| HTTP 403 at package repository root | Actual InRelease URL returned 200; signed apt repository installation succeeded. |
| Forwarder initially received connection refused | Enable Splunk receiver on TCP 9997 and verify active forward-server status. |

Resource observations: Wazuh Manager active with all five infrastructure services running; later NIDS sample showed 3.5 GiB usable RAM, 1.6 GiB available and zero swap used. These are point-in-time observations, not a load benchmark.
