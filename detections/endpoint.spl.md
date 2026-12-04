# Endpoint analytics

## Severity distribution
```spl
index=hids_wazuh | stats count by rule.level | sort - rule.level
```
## Alerts by endpoint
```spl
index=hids_wazuh | stats count by agent.name
```
## File integrity changes
```spl
index=hids_wazuh rule.groups=syscheck | stats count by agent.name syscheck.path syscheck.event | sort - count
```
## Failed authentication
```spl
index=hids_wazuh rule.groups=authentication_failed | stats count by agent.name data.srcip | sort - count
```
## Web log alerts
```spl
index=hids_wazuh location="/var/log/apache2/*" | stats count by rule.id rule.description | sort - count
```
