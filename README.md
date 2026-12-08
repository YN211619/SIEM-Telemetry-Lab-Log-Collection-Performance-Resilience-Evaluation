# SIEM Telemetry Lab

> Bachelor Thesis / Practical Cybersecurity Project  
> Comparative evaluation of log collection agents in a SIEM architecture

![Architecture](screenshots/lab-topology.png)

## Why this project?

Security monitoring is only as reliable as the telemetry feeding the SIEM.

This project evaluates how different log collection approaches affect:

- endpoint resource consumption
- log quality and normalization
- transport reliability
- buffering during SIEM outages
- operational administration
- integration with security products

The project was conducted in a cybersecurity practice context and focuses on
skills relevant to junior SOC / Security Operations roles.

## What I built

A controlled Windows/Linux SIEM lab using:

- Splunk Enterprise
- Splunk Universal Forwarder
- NXLog Community Edition
- rsyslog
- systemd-journald
- Windows Defender
- Suricata
- ClamAV
- PowerShell
- Bash

## Architecture

[diagram]

## Experiments

### 1. Idle Baseline

5 independent runs × 10 minutes

Objective:
Measure baseline CPU/RAM consumption and agent behavior.

### 2. Full Load

5 independent runs × 10 minutes

Objective:
Evaluate resource consumption, parsing, filtering and log handling under load.

### 3. SIEM Outage

5 independent runs

- SIEM unavailable for 5 minutes
- 2-minute recovery / flush observation

Objective:
Evaluate buffering, caching and recovery behavior.

## Key findings

| Agent | Idle RAM | Load RAM | Main strength |
|---|---:|---:|---|
| Splunk UF | ~196 MB | ~198 MB | SIEM integration / centralized management |
| NXLog CE | ~19 MB | ~20 MB | Low endpoint footprint |
| rsyslog | ~4.3 MB | ~5.4 MB | Native Linux efficiency |
| journald + UF | <0.01 MB* | ~193 MB | Structured Linux telemetry |

*Measurement refers to the measured forwarder process under the documented test setup.

## Operational conclusion

There is no universally best log agent.

The recommended architecture depends on:

- endpoint resources
- required logging depth
- SIEM ecosystem
- centralized management requirements
- data normalization needs
- resilience requirements

## What I learned

- SIEM architecture
- Windows Event Logs
- Linux journald / syslog
- log forwarding
- parsing and normalization
- PowerShell
- Bash
- endpoint telemetry
- network troubleshooting
- resilience testing
- technical comparison and documentation

## SOC relevance

This project demonstrates hands-on foundations for:

- log analysis
- SIEM operations
- security telemetry
- Windows/Linux monitoring
- troubleshooting
- alert investigation foundations
- structured technical documentation

## Limitations

This is a controlled laboratory evaluation, not a production SOC.

The project does not claim full incident-response, malware-analysis,
penetration-testing or enterprise-scale detection engineering capability.

## Future work

- Microsoft Sentinel + KQL
- EDR telemetry
- MITRE ATT&CK mapped detections
- threat hunting scenarios
- incident-response playbooks
- detection-as-code
