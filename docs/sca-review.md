# Security Configuration Assessment (SCA)

Wazuh SCA evaluates endpoint configurations against the Ubuntu 24.04 CIS policy. Unlike CVE matching, it checks local configuration and security controls. The endpoint logs confirmed that the policy was loaded and the assessment started.

## Review procedure

On Target, check the latest assessment messages:

```bash
sudo grep -E 'sca:.*(Loaded policy|Evaluation finished|scan finished)' /var/ossec/logs/ossec.log | tail -20
```

On NIDS, use the Manager API with authorized credentials to retrieve the assessment policy and failed checks for agent 001. Consult the installed API schema before issuing requests; keep the authentication token private. Record the check identifier, rationale, current result, and remediation. Do not change deliberately vulnerable lab settings without considering the experiment requirements.

## Assessment topics

| Area | Review objective |
|---|---|
| SSH | Verify authentication and remote-access policies |
| Filesystem permissions | Review ownership and access restrictions on critical configuration files |
| Audit and logging | Verify authentication and security event collection |

These are review categories, not asserted failed checks. Record three actual recommendations from the completed CIS assessment before applying any remediation. Re-run the assessment and compare evidence after changes.
