# Lab Architecture

## 1. Purpose and scope

This document describes the isolated academic laboratory used in the Bachelor thesis *Systemüberwachung mit Agenten und SIEM: vergleichende Analyse und Evaluation marktgängiger Log-Agenten innerhalb einer SIEM-Architektur* (FH Münster, Computer Science, 2026), carried out in a practical cybersecurity context with **CBER Sàrl-S**.

The lab was built to compare log collection and forwarding approaches under controlled conditions. The comparison focused on endpoint resource consumption, log structure and quality, SIEM integration, administration, and behaviour during a temporary loss of connectivity to the SIEM.

**Scope boundary:** this is a description of the thesis test environment. It is not a diagram of CBER's corporate network or any customer production environment. The hostnames, subnet, IP addresses, DNS name, and ports below are the identifiers used by the academic lab. No customer systems, customer data, credentials, private keys, or internal production architecture are described here.

## 2. Infrastructure overview

The test environment consisted of a macOS host and two virtual endpoints:

| Layer | Component | Role in the lab |
|---|---|---|
| Physical host | macOS on Apple M4, ARM64 | Hosted the virtual lab and central SIEM destination. |
| Virtualization | UTM using QEMU and Apple's Hypervisor framework | Ran the guest operating systems in an isolated virtual network. |
| Windows endpoint | Windows 11 Pro, ARM64 (`win_pc1`) | Hosted the two Windows collection configurations evaluated in the thesis. |
| Linux endpoint | Ubuntu 24.04 LTS, ARM64 (`lin_pc1`) | Hosted the two Linux collection configurations evaluated in the thesis. |
| Central log destination | Splunk Enterprise on the macOS host (`splunk-lab.local`) | Received the forwarded telemetry for inspection and comparison. |

The host and guest systems used the ARM64 architecture. This avoided cross-architecture instruction emulation in the virtual machines. CPU and memory allocations for the virtual machines were kept fixed, and a clean UTM snapshot was restored before each measurement run to provide a consistent starting point.

The collector configurations were tested sequentially or on isolated cloned systems. They were not all run concurrently on the same endpoint for a single measurement, because parallel collector processes could have affected the resource measurements.

## 3. Virtual network

The thesis describes a closed virtual subnet for communication between the guest systems and the Splunk destination.

| Lab component | Lab identifier | Address / name |
|---|---|---|
| Virtual subnet | — | `192.168.64.0/24` |
| Windows endpoint | `win_pc1` | `192.168.64.5` |
| Linux endpoint | `lin_pc1` | `192.168.64.4` |
| Splunk destination | — | `splunk-lab.local` |

The guest network adapters used the `virtio-net-pci` interface. The thesis identifies the virtual machines' addresses and the Splunk destination DNS name, but this architecture document does not assign an IP address to the Splunk host because no host address is stated in the network description used here.

### Collector transport paths

| Collection configuration | Destination / transport | Lab port |
|---|---|---:|
| Splunk Universal Forwarder on Windows | Splunk-to-Splunk (S2S) over TCP | `9997` |
| NXLog Community Edition on Windows | TCP forwarding | `1514` |
| rsyslog on Linux | TCP Syslog | `514` |
| Journald read by Splunk Universal Forwarder on Linux | Splunk-to-Splunk (S2S) over TCP | `9997` |

These ports identify the test-lab listeners used for the experiments; they should not be interpreted as a production network standard or a recommendation to expose these services publicly.

## 4. High-level logical architecture

The following diagram shows the alternative collection paths that were evaluated. Each platform had two candidate configurations. The alternatives were tested in isolation or sequentially, rather than being treated as a single production deployment with every collector active at once.

```mermaid
flowchart TB
    subgraph HOST["macOS host · Apple M4 · ARM64"]
        SIEM["Splunk Enterprise\nCentral log destination\nsplunk-lab.local"]

        subgraph UTM["UTM / QEMU · isolated virtual lab"]
            subgraph WINDOWS["Windows 11 Pro · ARM64 · win_pc1"]
                WLOG["Windows Security Event Log\nWindows Defender operational events\nSuricata EVE JSON"]
                WUF["Splunk Universal Forwarder\nXML event rendering / S2S"]
                WNX["NXLog Community Edition\nJSON transformation / TCP"]
                WLOG --> WUF
                WLOG --> WNX
            end

            subgraph LINUX["Ubuntu 24.04 LTS · ARM64 · lin_pc1"]
                LLOG["systemd journal\nClamAV messages\nSuricata messages"]
                LRS["rsyslog\nSyslog template / TCP"]
                LUF["Splunk Universal Forwarder\nJournald API input / S2S"]
                LLOG --> LRS
                LLOG --> LUF
            end
        end

        WUF -->|"TCP 9997 · S2S"| SIEM
        WNX -->|"TCP 1514"| SIEM
        LRS -->|"TCP 514 · Syslog"| SIEM
        LUF -->|"TCP 9997 · S2S"| SIEM
    end
```

The diagram is a simplified logical view of the thesis environment. It does not show every configuration directive, local file, or test generator.

## 5. Endpoint log sources

### 5.1 Windows endpoint

The Windows test machine provided operating-system and security-product telemetry:

- **Windows Security Event Log:** security audit events selected for the collection tests.
- **Windows Defender:** events from its operational event channel.
- **Suricata:** structured events written to the EVE JSON output file.

Two collection configurations were evaluated against these sources:

**Splunk Universal Forwarder**

- Used `inputs.conf` to define monitored sources and `outputs.conf` to define the forwarding destination.
- Collected the Windows Security channel and rendered Windows events as XML using `renderXml = true`.
- Used a five-second checkpoint interval for the Windows Event Log input.
- Collected Windows Defender operational events and monitored the Suricata EVE JSON file.
- Forwarded data to Splunk using S2S over TCP port `9997`.

**NXLog Community Edition**

- Used a consolidated `nxlog.conf` configuration.
- Read Windows Event Log data through `im_msvistalog`.
- Transformed Windows events into JSON using the JSON module and `to_json`.
- Collected Windows Defender operational events and monitored the Suricata EVE JSON file through file input.
- Used `SavePos TRUE` to preserve file read positions for monitored files.
- Forwarded data over TCP port `1514`.

### 5.2 Linux endpoint

The Ubuntu test machine used the system journal and security-related service messages as log sources:

- **systemd-journald:** local system and service events, including authentication-related records.
- **ClamAV:** antivirus-related messages available through the system journal / configured Syslog facility.
- **Suricata:** IDS-related messages made available through the configured Syslog facility and journal path.

Two collection configurations were evaluated:

**rsyslog**

- Used modular configuration files under `/etc/rsyslog.d/`.
- Collected ClamAV messages from Syslog facility `local6` and Suricata messages from `local5`.
- Also forwarded system authentication and authorization messages using the `auth` and `authpriv` facilities.
- Applied a custom Syslog template for forwarding to the Splunk destination.
- Forwarded data over TCP port `514`.

**systemd-journald read by Splunk Universal Forwarder**

- Used the Splunk Universal Forwarder with the Splunk NIX add-on input to read directly from the systemd journal API.
- Disabled the separate line-based `/var/log/auth.log` input in this setup to avoid duplicate collection of the same authentication data.
- Selected security-related records through journal filters, including Syslog facilities `4` and `10`.
- Collected ClamAV records by filtering for the `clamav-daemon.service` systemd unit.
- Collected Suricata records through the configured journal input and the corresponding local facility (`local5`, represented by Syslog facility value `21`).
- Forwarded data to Splunk using S2S over TCP port `9997`.

## 6. Test workload and security telemetry

The endpoint security components provided log sources for the collection tests. The thesis also used scripts to generate repeatable workload and test records.

The Windows workload included selected account-management and authentication events, PowerShell Script Block Logging (`4104`), registry activity, performance-counter activity, and multi-line UTF-16 LE text records. The Linux workload generated journal messages for simulated IDS, antivirus, and authentication activity, as well as multi-line JSON test content.

The work assessed whether the collectors could read, transform, preserve, and forward telemetry. It **did not** assess the malware-detection effectiveness of Windows Defender or ClamAV, nor the intrusion-detection accuracy of Suricata.

## 7. Resource measurement instrumentation

Resource monitoring was performed separately from the log-forwarding path. The monitoring scripts sampled the target collector processes every two seconds and wrote the measurements to CSV files.

| Platform | Measurement implementation | Memory metric described in the thesis |
|---|---|---|
| Windows 11 Pro | PowerShell using CIM/WMI process performance data | `PrivateBytes`, converted from bytes to MB |
| Ubuntu 24.04 LTS | Bash using process IDs and `ps` process statistics | Resident Set Size (RSS), converted from KB to MB |

The Windows CPU process value was normalized by the number of logical processors. Linux process CPU and RSS values were collected through the Linux process utilities. These platform-specific measurement methods are important when interpreting the results: Windows `PrivateBytes` and Linux RSS are different memory metrics and should not be treated as directly equivalent measurements.

## 8. Operational test sequence

The practical work followed a controlled sequence:

1. Prepare the virtual lab and the central Splunk destination.
2. Restore the clean VM snapshot or use an isolated clone for the relevant collector configuration.
3. Configure the selected log collection path and validate that the expected events reach Splunk.
4. Run the resource-monitoring script independently of the collector.
5. Execute the relevant idle, workload, or SIEM-unavailability scenario.
6. Preserve the measurement output and use the repeated runs as the basis for the comparison.

The quantitative scenarios were repeated five times per collection configuration. The idle and full-load scenarios each used a ten-minute observation window. The SIEM outage scenario interrupted connectivity for five minutes while workload generation continued, followed by a two-minute recovery observation.

## 9. Interpretation and limitations

- The measurements describe the specified virtual lab, operating-system versions, collector configurations, workload scripts, and measurement approach. They are not universal product benchmarks.
- Windows and Linux resource values were gathered using different operating-system interfaces and different memory metrics. Cross-platform numerical comparisons require this caveat; within-platform comparisons are more meaningful.
- The lab used Splunk Enterprise as a common destination. This made it possible to compare how each collection configuration behaved in the same SIEM environment, but it does not establish how the same collectors would behave with every other SIEM product.
- The thesis focused on log collection, forwarding, resource use, data quality, and resilience. It was not a complete SOC deployment, penetration test, or evaluation of the endpoint security products' detection capabilities.
- UberAgent was reviewed in the theoretical analysis but was not part of the practical lab measurements.

## 10. Confidentiality boundary

This document intentionally describes only the academic test environment and the aggregated technical setup used for the Bachelor thesis. It does not document CBER's internal corporate network, customer networks, customer names, non-public architecture, credentials, private keys, or non-anonymized operational logs. Any future configuration examples, logs, or screenshots added to this repository must be checked for confidential company or customer information before publication.

## Source within the Bachelor thesis

This document is based on the thesis sections covering the lab schematic and measurement scripts (Chapter 2), the experimental method (Chapter 4), and the practical lab infrastructure, collector configurations, and test scenarios (Chapter 5, Sections 5.1–5.3). It is a public-facing summary and does not reproduce the original thesis configuration files.
