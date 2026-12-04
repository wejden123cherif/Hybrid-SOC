# Deployment and verification guide

## 1. Network and time

Configure VMnet1 and VMnet2 using the [address plan](architecture.md). Use VMnet8 only for installation. Verify `ip -br a`, `ip route`, forwarding settings and Chrony with `chronyc sources -v` and `chronyc tracking`. Confirm passive observation of traffic between Kali and Target with tcpdump on ens37.

## 2. Network monitoring

Install Suricata and Zeek from their signed package sources. Merge the [configuration snippets](../configs/README.md), update the ET Open rules, configure JSON outputs and enable capture preparation before starting monitoring.

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo /opt/zeek/bin/zeekctl check
sudo /opt/zeek/bin/zeekctl deploy
sudo /opt/zeek/bin/zeekctl status
```

## 3. SIEM

Install Splunk Enterprise on SOC and Universal Forwarder on the detection server. Enable receiver TCP 9997, create indexes before enabling monitors, and merge the reference inputs and outputs. Use separate non-root service accounts. Grant only necessary read/traverse permissions to the forwarder and verify permissions again after rotation. Do not make sensitive logs world-readable.

```bash
sudo -u splunkfwd /opt/splunkforwarder/bin/splunk btool check
sudo -u splunkfwd /opt/splunkforwarder/bin/splunk list forward-server
```

Run `index=nids_suricata OR index=nids_zeek OR index=hids_wazuh | stats count by index` in Splunk to inspect ingestion.

## 4. Endpoint monitoring

Install Wazuh Manager and Agent from signed packages of matching versions. On Target, set the manager and registration server to 192.168.123.11 and agent name to target-server. Restrict enrollment access to the intended management peer. Configure FIM and log sources; avoid duplicate directory declarations and duplicate auth events from Journald and auth.log. Preserve other journal coverage where required.

```bash
sudo /var/ossec/bin/wazuh-syscheckd -t
sudo /var/ossec/bin/wazuh-logcollector -t
sudo systemctl restart wazuh-agent
```

On the Manager:

```bash
sudo /var/ossec/bin/agent_control -l
sudo /var/ossec/bin/agent_control -i 001
sudo /var/ossec/bin/wazuh-logtest
```

Check alert JSON for agent.id, agent.name, rule.id, rule.level and location. Never publish client.keys.

## 5. Analytics and visualization

Use the [detection catalog](../detections/README.md) and [dashboard design](../dashboards/README.md). Configure TLS and restricted credentials appropriate to the chosen datasource. Disconnect NAT, check isolation and take snapshots before running the [validation methodology](../experiments/README.md).
