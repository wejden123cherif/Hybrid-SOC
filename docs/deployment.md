# Deployment and verification guide

This guide describes the four-VM laboratory build and the intended integration workflow. Configuration snippets are reference material: merge them into vendor defaults rather than replacing whole configuration files. Commands run on the VM identified in each section. Use official signed packages; the versions below are the recorded lab baseline, not a recommendation to install obsolete software in production.

## 1. Virtual infrastructure

Use VMware Workstation with four VMs: Kali, Ubuntu Target, Ubuntu NIDS/HIDS and Ubuntu SOC. The Ubuntu baseline is 24.04. Allocate resources according to host capacity; avoid exhausting the Windows host. Keep snapshots outside this repository.

| Network | Mode | Subnet | Purpose |
|---|---|---|---|
| VMnet1 | Host-only | 192.168.123.0/24 | Management and telemetry |
| VMnet2 | Host-only, host adapter and DHCP disabled | 192.168.10.0/24 | Isolated test traffic |
| VMnet8 | NAT | 192.168.12.0/24 in this lab | Temporary package retrieval |

Use the [addressing plan](architecture.md) and [Netplan examples](../configs/network/). Check actual interface names first; apply changes from the VM console to avoid losing SSH access.

```bash
ip -br a
ip route
sudo netplan generate
sudo netplan try
sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding
```

Both forwarding values must be zero. No default gateway belongs on either isolated segment. Disconnect NAT on all VMs before test traffic. Verify Target reachability from Kali and management reachability from Windows.

## 2. Target application and clock source

On Target, install the web stack and clock service:

```bash
sudo apt update
sudo apt install apache2 mariadb-server php libapache2-mod-php php-mysqli php-gd git chrony
sudo systemctl enable --now apache2 mariadb chrony
```

Obtain DVWA from its [official repository](https://github.com/digininja/DVWA) under /var/www/html/dvwa. Follow its installation guide: create a dedicated MariaDB database and limited database account, copy the example configuration, enter local credentials privately, and initialize through the setup page. Do not commit config.inc.php. Restrict access to localhost and the authorized Kali address, deny HTTP access to private configuration files, and keep the application on its safe setting until isolation is confirmed.

```bash
sudo apache2ctl configtest
sudo systemctl reload apache2
sudo ss -lntp
```

From Kali, verify HTTP reachability to 192.168.10.20. A redirect to the DVWA login page is expected with authentication enabled.

Merge [Target Chrony settings](../configs/chrony/target.conf) into /etc/chrony/chrony.conf. Disable external pool and DHCP source declarations for isolated operation. On Kali and the two management clients use the corresponding server snippets in [configs/chrony](../configs/chrony/).

```bash
sudo systemctl restart chrony
chronyc sources -v
chronyc tracking
```

Clients should select Target as their source. Local stratum 10 provides consistent relative time, not externally verified UTC.

## 3. Passive network capture — NIDS

Install capture utilities and prepare ens37:

```bash
sudo apt install tcpdump ethtool acl
sudo ip link set dev ens37 up promisc on
sudo ethtool -K ens37 gro off gso off tso off lro off
ip -br a
ip -d link show ens37
sudo ethtool -k ens37
```

Use the [capture service](../configs/systemd/nids-capture.service) to make preparation persistent. Copy the reviewed unit to /etc/systemd/system/nids-capture.service and enable it.

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now nids-capture.service
sudo tcpdump -ni ens37 -c 10 'host 192.168.10.10 and host 192.168.10.20'
```

Generate ordinary connectivity traffic between Kali and Target. Confirm the sensor observes both directions without an address on ens37. Check packet drops and that the source is not the Windows host adapter.

## 4. Suricata — NIDS

Recorded version: 7.0.3.

```bash
sudo apt install suricata suricata-update
sudo suricata-update
sudo cp -a /etc/suricata/suricata.yaml /etc/suricata/suricata.yaml.backup
```

Merge [YAML settings](../configs/suricata/settings.yaml) into the installed configuration, preserving the AF_PACKET and EVE defaults appropriate to the host. Set HOME_NET to the monitored subnet, EXTERNAL_NET to any for this internal-threat lab, and AF_PACKET interface to ens37. Copy [local.rules](../configs/suricata/local.rules) into /etc/suricata/rules/ and reference it alongside the ET Open rules. Make the service depend on capture preparation and ensure any distro-specific interface settings agree.

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo systemctl enable --now suricata
sudo systemctl restart suricata
sudo systemctl status suricata --no-pager
sudo tail -n 1 /var/log/suricata/eve.json
```

Capture evidence: loaded rule count, zero failed rules, service status, EVE JSON and capture statistics. The local signatures are heuristic: a SYN threshold is not conclusive proof of a scan; a scanner User-Agent is spoofable.

## 5. Zeek — NIDS

Recorded major release: 8.0, installed from the official Zeek OBS packages for Ubuntu 24.04. Use the [Zeek installation documentation](https://docs.zeek.org/) for the signed repository procedure. Install zeek-8.0 and use the /opt/zeek installation tree.

Merge [node.cfg](../configs/zeek/node.cfg), [networks.cfg](../configs/zeek/networks.cfg), [local.zeek](../configs/zeek/local.zeek) and [failed-connections.zeek](../configs/zeek/failed-connections.zeek). In zeekctl.cfg set PrivateAddressSpaceIsLocal=0 once. Keep the installed default policies; add the JSON and custom notice loads.

```bash
sudo /opt/zeek/bin/zeekctl check
sudo /opt/zeek/bin/zeekctl deploy
sudo /opt/zeek/bin/zeekctl status
sudo ls -l /opt/zeek/logs/current/
```

For persistence install the [Zeek systemd unit](../configs/systemd/zeek.service) and enable it after reviewing the paths. Zeek connection logs describe flows, and notices highlight policy matches. Failed connection notices depend on when connection records are emitted; idle or incomplete sessions may delay detection.

## 6. Splunk Enterprise — SOC

Recorded version: 10.4.3, build 4174a2deda5d. Obtain the matching Linux amd64 DEB from [Splunk downloads](https://www.splunk.com/en_us/download/splunk-enterprise.html); verify vendor checksums where provided.

```bash
sudo dpkg -i ./splunk-10.4.3-4174a2deda5d-linux-amd64.deb
sudo -u splunk /opt/splunk/bin/splunk start --accept-license
```

The filename above is illustrative; use the actual downloaded filename. Check that the package-created splunk account owns its installation before starting. Set the admin password interactively and never store it in Git. To enable systemd management, stop the instance first:

```bash
sudo -u splunk /opt/splunk/bin/splunk stop
sudo /opt/splunk/bin/splunk enable boot-start -systemd-managed 1 -user splunk -group splunk
sudo systemctl enable --now Splunkd.service
sudo -u splunk /opt/splunk/bin/splunk enable listen 9997
sudo -u splunk /opt/splunk/bin/splunk add index nids_suricata
sudo -u splunk /opt/splunk/bin/splunk add index nids_zeek
sudo -u splunk /opt/splunk/bin/splunk add index hids_wazuh
sudo ss -lntp | grep -E ':(8000|8089|9997)\b'
```

If an index already exists, inspect it rather than recreating it. [Index configuration](../configs/splunk/indexes.conf) contains suggested storage caps, not measured live limits. Review retention and free disk. Access the web UI through management IP 192.168.123.30:8000, preferably via SSH tunnel or properly configured TLS. Restrict the receiver to the detection server and management interfaces.

## 7. Splunk Universal Forwarder — NIDS

Obtain the matching 10.4.3 Universal Forwarder DEB from the official Splunk download site. Install it, verify the splunkfwd service account, and initialize it as that account. Place the [inputs](../configs/splunk/inputs.conf) and [outputs](../configs/splunk/outputs.conf) in /opt/splunkforwarder/etc/system/local/ after reviewing existing configuration. Create all required indexes before enabling monitors.

Grant least-privilege traversal and read ACLs for Suricata and Zeek log paths, including Zeek's current symlink target. Test permissions as splunkfwd. For Wazuh, the alerts directory and its ancestors require traversal and the alert file requires read access; use default ACLs only on the narrow log directory and verify behavior after rotation. Never recursively open /var/ossec or copy registration keys.

```bash
sudo -u splunkfwd test -r /var/log/suricata/eve.json
sudo -u splunkfwd /opt/splunkforwarder/bin/splunk btool check
sudo -u splunkfwd /opt/splunkforwarder/bin/splunk stop
sudo /opt/splunkforwarder/bin/splunk enable boot-start -systemd-managed 1 -user splunkfwd -group splunkfwd
sudo systemctl enable --now SplunkForwarder.service
sudo -u splunkfwd /opt/splunkforwarder/bin/splunk list forward-server
```

For an already systemd-managed instance, restart the existing unit instead of re-enabling boot-start. Confirm active forwarding to 192.168.123.30:9997. In Splunk:

```spl
(index=nids_suricata OR index=nids_zeek OR index=hids_wazuh)
| stats count latest(_time) as last_seen by index host sourcetype
| convert ctime(last_seen)
```

Validate source-specific timestamps and extracted fields; forwarding transport and event indexing are separate checks.

## 8. Wazuh Manager — NIDS

Recorded version: 4.14.11-1. Manager only; no native Indexer or Dashboard. Temporarily enable NAT for package downloads, then configure management restrictions. Use the official signed APT repository on NIDS and Target:

```bash
sudo apt update
sudo apt install gnupg curl apt-transport-https
curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH | sudo gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/wazuh.gpg --import
sudo chmod 644 /usr/share/keyrings/wazuh.gpg
echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" | sudo tee /etc/apt/sources.list.d/wazuh.list
sudo apt update
```

Check the key fingerprint against vendor documentation before trusting it. On NIDS:

```bash
apt-cache policy wazuh-manager
sudo apt install wazuh-manager=4.14.11-1
sudo cp -a /var/ossec/etc/ossec.conf /var/ossec/etc/ossec.conf.backup
```

Merge [manager settings](../configs/wazuh/manager-settings.xml) and [startup override](../configs/systemd/wazuh-manager-override.conf) (install as /etc/systemd/system/wazuh-manager.service.d/override.conf). The native vulnerability engine can report errors without Indexer; do not equate scanner enabled with functional CVE assessment. Disable the scanner as well if a clean manager-only deployment requires it. See [troubleshooting](troubleshooting.md).

```bash
sudo systemctl daemon-reload
sudo /var/ossec/bin/wazuh-modulesd -t
sudo systemctl enable --now wazuh-manager
sudo /var/ossec/bin/wazuh-control status
sudo ss -lntp | grep -E ':(1514|1515|55000)\b'
sudo ls -lh /var/ossec/logs/alerts/alerts.json
```

Restrict 1514/1515 to the intended agent and management network; restrict API 55000 to authorized administrators. Review local firewall policy before opening any ports. No enrollment keys or API tokens belong in this repository.

## 9. Wazuh Agent — Target

Use the same signed APT setup and matching version.

```bash
nc -vz -w 3 192.168.123.11 1514
nc -vz -w 3 192.168.123.11 1515
sudo env WAZUH_MANAGER="192.168.123.11" WAZUH_REGISTRATION_SERVER="192.168.123.11" WAZUH_AGENT_NAME="target-server" apt-get install wazuh-agent=4.14.11-1
sudo systemctl daemon-reload
sudo systemctl enable --now wazuh-agent
sudo systemctl status wazuh-agent --no-pager
```

On NIDS:

```bash
sudo /var/ossec/bin/agent_control -l
sudo /var/ossec/bin/agent_control -i 001
sudo grep '"id":"001"' /var/ossec/logs/alerts/alerts.json | tail -n 1 | python3 -m json.tool
```

Agent 000 is the manager's built-in local identity; 001 is the remote Target identity. Check the actual assigned ID. Agent IP is not necessarily the attack source.

On Target back up ossec.conf and merge [monitoring settings](../configs/wazuh/agent-monitoring.xml). Keep default exclusions, remove duplicate /etc directory declarations, and review every credential-bearing file before enabling content diffs. Use auth.log for explicit authentication collection; avoid duplicating authentication events from Journald. Preserve broader journal coverage where appropriate.

```bash
sudo /var/ossec/bin/wazuh-syscheckd -t
sudo /var/ossec/bin/wazuh-logcollector -t
sudo systemctl restart wazuh-agent
sudo grep 'Monitoring path:' /var/ossec/logs/ossec.log | tail -7
sudo grep 'Analyzing file:' /var/ossec/logs/ossec.log | tail -10
```

Check real-time and report_changes options for /etc and /var/www/html. Review the [CIS SCA assessment](sca-review.md). On NIDS, merge the [local rules](../configs/wazuh/local_rules.xml), validate parent rule IDs and decoded fields with the installed ruleset, test via wazuh-logtest and validate/restart Manager only when the rules pass.

## 10. Wazuh ingestion and SIEM analytics

On NIDS, verify splunkfwd can read alerts.json without weakening its original mode, then enable the HIDS monitor in inputs.conf and restart the forwarder.

```bash
sudo -u splunkfwd test -r /var/ossec/logs/alerts/alerts.json
sudo -u splunkfwd /opt/splunkforwarder/bin/splunk btool inputs list --debug
sudo systemctl restart SplunkForwarder.service
```

```spl
index=hids_wazuh | stats count by agent.name rule.level
```

Use the [detection catalog](../detections/README.md), save the analytical searches as reports, create the scheduled alerts, and apply the correlation logic. Validate field extraction with real data, not just a successful search submission.

## 11. Grafana — SOC

Install Grafana from its [official package instructions](https://grafana.com/docs/grafana/latest/setup-grafana/installation/). Enable the grafana-server unit, change the initial credentials, and restrict the UI to management access.

```bash
sudo systemctl enable --now grafana-server
sudo systemctl status grafana-server --no-pager
```

Choose a compatible Splunk datasource (license availability must be checked) or an authenticated server-side adapter exposing approved aggregate queries. Configure certificates and restricted credentials server-side. Map the [dashboard specifications](../dashboards/README.md) to the selected datasource. Configure period, source and severity controls, refresh interval and dashboard JSON export.

## 12. Final validation

Disconnect NAT on every VM. Confirm interfaces, routes, time synchronization, services and management-only listeners; snapshot the isolated lab. Execute the [controlled validation methodology](../experiments/README.md), capturing rule IDs, event timestamps, ingestion delay, false positives and cleanup. Monitor resource pressure and capture drops while running the combined workload.

The [implementation evidence](../evidence/README.md) records actual observed checks separately from the deployment instructions.
