# Architecture and design decisions

![Hybrid SOC graphical architecture](../architecture/hybrid-soc-architecture.svg)

The graphical architecture is a design view. The management interfaces and dedicated unnumbered capture interface are detailed below.

## Addressing plan

| VM | Monitored network (VMnet2) | Management (VMnet1) |
|---|---|---|
| Kali | 192.168.10.10 | — |
| Target | 192.168.10.20 | 192.168.123.20 |
| Detection server | ens37, no IP | ens38, 192.168.123.11 |
| SOC | — | 192.168.123.30 |

VMnet2 is an isolated host-only segment with the host adapter and DHCP disabled. VMnet1 supports administrative access and telemetry transport. VMnet8 NAT is temporary for package retrieval; disconnect it before controlled experiments. Disable IP forwarding and do not add gateways to the isolated segments.

## Data paths

| Source | Destination | Transport |
|---|---|---|
| Kali/Target traffic | Suricata and Zeek | Passive L2 observation |
| Target agent | Wazuh Manager | TCP 1514; enrollment TCP 1515 |
| Universal Forwarder | Splunk | TCP 9997 |
| Browser | Splunk UI | TCP 8000 |
| Analytics client | Splunk management API | TCP 8089 |
| Browser | Grafana UI | TCP 3000 (default) |
| Chrony clients | Target time source | UDP 123 |

Wazuh REST API (55000) is not necessary for agent communication. Restrict administrative endpoints and enrollment to trusted management peers. The sensor capture NIC has no IPv4 or IPv6 address; promiscuous reception is verified with peer traffic rather than assuming VMware visibility.

## Engineering trade-offs

The manager shares the detection VM with Suricata and Zeek to reduce VM overhead on a 16 GB host. Monitor RAM, swap, disk, CPU and packet drops during combined workloads. Splunk is the alert analytics layer; it does not replace Wazuh's CVE matching engine or native vulnerability inventory. The native Indexer and Dashboard are outside the architecture. Vulnerability detection requires separate compatibility checks, including feed availability and inventory storage.

Chrony uses a local stratum-10 source on Target for consistent relative time in an isolated lab, not a guarantee of absolute UTC accuracy.
