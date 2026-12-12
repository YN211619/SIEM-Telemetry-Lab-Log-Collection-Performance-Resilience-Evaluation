# Collector Comparison Matrix

## 1. Purpose and scope

This document consolidates the findings of the Bachelor thesis evaluation of four log-collection configurations in the academic SIEM lab. It is a decision aid for the tested environment, not a universal product ranking.

The configurations were evaluated on their respective operating systems:

- **Windows 11 Pro ARM64:** Splunk Universal Forwarder (UF)
- **Windows 11 Pro ARM64:** NXLog Community Edition
- **Ubuntu 24.04 LTS ARM64:** rsyslog
- **Ubuntu 24.04 LTS ARM64:** systemd-journald collected by Splunk UF

These are four practical configurations across two platforms, not four agents tested on one identical operating system and source interface.

## 2. Quantitative comparison

The following values are the detailed results reported in the thesis. CPU and memory values are averages across five runs, with standard deviations where reported. Outage figures refer to the five-minute SIEM interruption phase.

### 2.1 Idle baseline

| Configuration | Average CPU | Average memory |
|---|---:|---:|
| Windows – Splunk UF | 1.34 ± 0.04% | 195.97 ± 1.37 MB |
| Windows – NXLog CE | 0.47 ± 0.06% | 19.02 ± 0.16 MB |
| Linux – rsyslog | 0.00% | 4.29 ± 0.26 MB |
| Linux – Journald + UF | 0.66 ± 0.20% | <0.01 MB* |

### 2.2 Continuous load

| Configuration | Average CPU | Average memory |
|---|---:|---:|
| Windows – Splunk UF | 1.72 ± 0.16% | 197.99 ± 1.43 MB |
| Windows – NXLog CE | 0.71 ± 0.08% | 19.71 ± 0.08 MB |
| Linux – rsyslog | 2.85 ± 0.45% | 5.42 ± 0.06 MB |
| Linux – Journald + UF | 2.95 ± 1.24% | 192.62 ± 98.53 MB |

### 2.3 SIEM outage

| Configuration | Average CPU | Average memory |
|---|---:|---:|
| Windows – Splunk UF | 1.87 ± 0.18% | 203.50 ± 0.70 MB |
| Windows – NXLog CE | 0.52 ± 0.07% | 20.42 ± 0.12 MB |
| Linux – rsyslog | 3.08 ± 0.07% | 24.43 ± 0.74 MB |
| Linux – Journald + UF | 5.47 ± 0.14% | 93.33 ± 0.93 MB |

\* The thesis reports less than 0.01 MB for Journald + UF at idle. This unusually low process-memory value should be checked against the original monitoring output before being interpreted as a reliable memory footprint.

**Measurement caveat:** Windows memory was measured as process `PrivateBytes`, whereas Linux memory was measured as process RSS. These are different operating-system metrics and are not strictly equivalent. Within-platform comparisons are more meaningful than direct Windows-versus-Linux memory comparisons.

## 3. Functional and operational comparison

| Evaluation criterion | Splunk UF (Windows) | NXLog CE (Windows) | rsyslog (Linux) | Journald + UF (Linux) |
|---|---|---|---|---|
| Primary input tested | Windows Event Log, Defender operational channel, Suricata EVE JSON | Windows Event Log, Defender operational channel, Suricata EVE JSON | Syslog sources including auth, ClamAV and Suricata | systemd journal, ClamAV and Suricata |
| Data representation observed | Structured Windows event XML and monitored file events | JSON-transformed Windows events and monitored file events | Syslog text | Structured journal fields and metadata |
| Forwarding path | Splunk-to-Splunk, TCP 9997 | TCP 1514 | Syslog TCP 514 | Splunk-to-Splunk, TCP 9997 |
| Source-side transformation/filtering | More limited in the tested forwarding workflow; central Splunk processing is important | Flexible event transformation and filtering in the NXLog configuration | Flexible rules and templates through RainerScript | Journal metadata and input filtering through UF input configuration |
| Network Syslog receiver role | Not provided by the tested UF configuration | Supported in the tested NXLog workflow | Supported in the tested rsyslog workflow | Journald is a local logging service, not a network Syslog receiver |
| Central configuration management | Strong integration with Splunk deployment management | Requires external management tooling for larger deployments | Requires external management tooling for larger deployments | Benefits from UF management capabilities |
| Configuration organization | Separate `inputs.conf` and `outputs.conf` | Central `nxlog.conf` | Modular files under `/etc/rsyslog.d/` | UF input configuration and Splunk NIX add-on |
| Main observed strength | Structured Windows event collection and centralized Splunk management | Low measured resource use on the tested Windows VM and flexible processing | Very low measured idle resource use and native Linux Syslog handling | Access to rich systemd journal metadata through the journal interface |
| Main observed trade-off | Higher measured memory use than NXLog CE on the tested Windows VM | Requires explicit configuration and appropriate downstream field mapping | Text-based Syslog may need more downstream parsing; occasional event loss was observed during the tested restart window | Resource use increased under load and during the outage scenario; measured memory varied substantially under load |

## 4. Decision matrix

The following qualitative matrix summarizes where each tested configuration may be a reasonable fit, based on the thesis observations.

| Operational need | Configuration aligned with the tested findings | Rationale and qualification |
|---|---|---|
| Windows event collection with structured event detail and Splunk-centric administration | Splunk UF | The tested Windows Event Log input provided structured XML, and UF supports centralized management through the Splunk ecosystem. |
| Lower measured resource use on the tested Windows endpoint | NXLog CE | NXLog CE used substantially less measured CPU and memory than UF in the Windows test scenarios. This is specific to the lab workload and VM. |
| Lightweight, native Linux Syslog collection | rsyslog | It had the lowest measured idle resource use in the tested configurations and supports native Syslog processing. The observed restart-window event loss should be considered. |
| Collection of systemd journal metadata for Linux security and service events | Journald + UF | The journal interface exposed structured metadata useful to SIEM analysis, while UF provided the forwarding path to Splunk. Resource use under load and outage should be assessed against endpoint capacity. |
| Network Syslog ingestion | NXLog CE or rsyslog | Both were configured as network Syslog collection paths in the lab. The tested UF and Journald input paths were not used as network Syslog listeners. |

This matrix is not a universal recommendation. Selection in another environment should account for event volume, endpoint capacity, required source coverage, buffering and queue configuration, operational management, licensing, support, and the downstream SIEM schema.

## 5. Contextual recommendations from the evaluation

For the CBER Sàrl-S project context, the thesis recommendations were:

- **Splunk UF** for central or critical Windows servers where structured event detail and centralized Splunk management are priorities.
- **NXLog CE** for Windows endpoints where a lower resource footprint is important in the tested use case.
- **Journald + UF** for critical Linux services where systemd journal metadata is valuable to analysis.
- **rsyslog** for standardized Linux nodes that need straightforward Syslog handling and a low measured resource footprint.

These recommendations derive from the academic lab evaluation and its workload. They are not claims about CBER production systems or guarantees for other deployments.

## 6. Important limitations

1. **Different operating systems and source interfaces:** the four configurations were not all tested on one common operating system or with identical input APIs.
2. **Different memory metrics:** Windows `PrivateBytes` and Linux RSS are not directly interchangeable.
3. **Lab-specific workload:** results depend on VM resource allocation, event sources, generated workload, collector versions and configuration, and the test environment.
4. **Journald idle-memory value:** the reported `<0.01 MB` value needs validation against the original CSV and monitoring script before it is used as a reliable footprint.
5. **Reported-value discrepancies:** small differences occur between detailed tables, charts and the thesis summary matrix. This document uses the detailed scenario values consistently and does not silently reconcile the discrepancies.
6. **Loss observation:** occasional event loss was reported for rsyslog during the restart window in this test setup, but no numerical loss rate was established.
7. **Detection effectiveness out of scope:** the experiments evaluated log collection and forwarding, not the detection accuracy of Windows Defender, ClamAV or Suricata.
8. **UberAgent:** it was reviewed theoretically but was not included in the practical comparison because a suitable evaluation licence was unavailable.

## 7. How to read this comparison

No single configuration was the best in every category. The practical choice depends on the operating system, log source, need for structured metadata, network ingestion requirements, endpoint resource budget, and how the collector will be managed.

Read the quantitative tables together with the methodology, collector configuration, log quality and integration, and resilience documents. They describe outcomes observed in this academic test lab; they do not establish universal performance rankings.

## 8. Source

This comparison is based on the Bachelor thesis:

*Systemüberwachung mit Agenten und SIEM: vergleichende Analyse und Evaluation marktgängiger Log-Agenten innerhalb einer SIEM-Architektur*, FH Münster, 2026.

The quantitative values are taken from the detailed experimental results. The qualitative comparisons and contextual recommendations summarize the thesis discussion and evaluation. The original thesis is not included in this public repository snapshot.
