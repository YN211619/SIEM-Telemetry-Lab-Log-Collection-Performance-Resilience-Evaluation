# SIEM Telemetry Lab

> **Bachelor Thesis Project | Comparative Evaluation of Log Collection Approaches in a SIEM Architecture**  
> Conducted in a practical cybersecurity context with **CBER Sàrl-S**  
> FH Münster · Computer Science · 2026

## Project overview

This repository documents the practical work and aggregated findings of my Bachelor thesis, *Systemüberwachung mit Agenten und SIEM: vergleichende Analyse und Evaluation marktgängiger Log-Agenten innerhalb einer SIEM-Architektur*.

The work examined how different log collection approaches affect endpoint resource consumption, telemetry quality, SIEM integration, administration, and recovery when the SIEM becomes temporarily unavailable. The aim was to create an evidence-based comparison that helps determine which approach is more suitable for different Windows and Linux requirements.

The evaluation was performed in an isolated virtual lab. **The results describe this test environment; they are not universal performance guarantees or measurements from a production customer infrastructure.**

## What was evaluated

Four platform-specific collection configurations were tested:

| Platform | Collection configuration | Main format / collection method |
|---|---|---|
| Windows 11 Pro (ARM64) | Splunk Universal Forwarder | Windows Event Log, rendered as XML |
| Windows 11 Pro (ARM64) | NXLog Community Edition | Windows Event Log, transformed to JSON |
| Ubuntu 24.04 LTS (ARM64) | rsyslog | Syslog over TCP, RFC 3164-style text |
| Ubuntu 24.04 LTS (ARM64) | systemd-journald read by Splunk Universal Forwarder | Native journal API and structured journal metadata |

In the last configuration, **systemd-journald is the local logging service; Splunk Universal Forwarder reads and forwards its events**. It is therefore more accurate to describe this as a journald–Splunk UF collection setup than as a standalone journald agent.

The thesis also reviewed UberAgent theoretically, but it was **not included in the practical lab evaluation** because a suitable evaluation license was not available.

## Lab environment and architecture

The lab was hosted on a macOS system with an Apple M4 processor. UTM/QEMU was used to run Windows 11 Pro and Ubuntu 24.04 LTS virtual machines. The host and guest systems used ARM64 architecture. Splunk Enterprise acted as the central log destination on the host. Fixed VM resource allocations and clean UTM snapshots were used to keep the starting conditions consistent between runs. The collector configurations were tested sequentially or on isolated cloned systems to avoid interference from parallel agent processes.

The thesis describes the following isolated lab network details:

| Component | Lab identifier | Lab address / endpoint |
|---|---|---|
| Virtual lab subnet | — | `192.168.64.0/24` |
| Windows endpoint | `win_pc1` | `192.168.64.5` |
| Linux endpoint | `lin_pc1` | `192.168.64.4` |
| Splunk destination | — | `splunk-lab.local` |

The collection paths used these lab transport endpoints:

| Collection path | Transport | Lab port |
|---|---|---:|
| Splunk Universal Forwarder | Splunk-to-Splunk (S2S) over TCP | `9997` |
| NXLog Community Edition | TCP forwarding | `1514` |
| rsyslog | TCP Syslog | `514` |
| Journald read by Splunk UF | Splunk-to-Splunk (S2S) over TCP | `9997` |

The hostname, addresses, and ports above belong to the **isolated academic test lab** described in the thesis. They are not presented as CBER production network details.

### High-level architecture

```mermaid
flowchart TB
    subgraph HOST["macOS host · Apple M4 · ARM64"]
        SPLUNK["Splunk Enterprise\n splunk-lab.local"]
        subgraph UTM["UTM / QEMU virtual lab"]
            subgraph WIN["Windows 11 Pro · ARM64 · win_pc1"]
                WLOG["Windows Security Event Log\nWindows Defender · Suricata"]
                WUF["Splunk Universal Forwarder\nXML / S2S"]
                WNX["NXLog Community Edition\nJSON / TCP"]
                WLOG --> WUF
                WLOG --> WNX
            end
            subgraph LINUX["Ubuntu 24.04 LTS · ARM64 · lin_pc1"]
                LLOG["systemd journal\nClamAV · Suricata"]
                LRS["rsyslog\nSyslog / TCP"]
                LUF["Splunk Universal Forwarder\nJournald input / S2S"]
                LLOG --> LRS
                LLOG --> LUF
            end
        end
        WUF -->|"TCP 9997"| SPLUNK
        WNX -->|"TCP 1514"| SPLUNK
        LRS -->|"TCP 514"| SPLUNK
        LUF -->|"TCP 9997"| SPLUNK
    end
```

The Windows and Linux configurations represent alternative collection approaches evaluated under controlled conditions. The diagram is a simplified documentation view of the thesis lab, not a production deployment blueprint.

### Configuration highlights from the thesis

- **Splunk UF on Windows:** separate `inputs.conf` and `outputs.conf`; Windows Security Event Log collection with `renderXml = true`; a five-second checkpoint interval; Windows Defender operational events and Suricata JSON file monitoring.
- **NXLog CE on Windows:** a consolidated `nxlog.conf`; native Windows Event Log input through `im_msvistalog`; JSON conversion with `xm_json` / `to_json`; file-position persistence with `SavePos TRUE` for monitored files.
- **rsyslog on Linux:** modular configuration under `/etc/rsyslog.d/`; RainerScript rules; ClamAV messages collected through `local6`, Suricata messages through `local5`, and system authentication events forwarded using TCP Syslog.
- **Journald via Splunk UF on Linux:** the Splunk Universal Forwarder used the Splunk NIX add-on input to read directly from the systemd journal API, including selected system security events and service-specific telemetry.

These are descriptions of the configurations used in the thesis. The corresponding original configuration files are not included in the current repository snapshot.

## Log sources and test data

The lab integrated operating-system and security-product telemetry to assess collection and forwarding:

- **Windows:** Windows Security Event Log, Windows Defender operational events, and Suricata EVE JSON output.
- **Linux:** systemd-journald, ClamAV messages, and Suricata messages.
- **Test-generated data:** scripted Windows and Linux events, Syslog/CEF-style streams, and structured multi-line test records used to assess parsing, encoding, filtering, and load handling.

The load tests included Windows security events such as Event IDs `4625`, `4720`, `4722`, `4724`, `4725`, and `4726`, as well as PowerShell Script Block Logging (`4104`). These events were generated as part of the lab workload. The thesis did **not** evaluate the protective effectiveness of Windows Defender, ClamAV, or Suricata; it evaluated the collection and forwarding of their telemetry.

## Methodology

The practical work followed four phases:

1. **Lab setup:** build the isolated virtual environment and prepare the central Splunk destination.
2. **Collector configuration:** configure the four collection approaches and connect the selected log sources.
3. **Data collection:** perform an administrative review and run three controlled measurement scenarios.
4. **Integrated evaluation:** combine resource measurements, log-format observations, operational characteristics, and a technical comparison matrix.

Each quantitative scenario was repeated **five times per collection configuration**. Resource measurements were collected by background scripts at **two-second intervals** and written to CSV files.

| Scenario | Test conditions | Main questions |
|---|---|---|
| Idle baseline | 10 minutes, no external load injection | What is the baseline CPU and memory footprint? |
| Full-load injection | 10 minutes of continuous scripted workload | How do the configurations behave under sustained event and file activity? |
| SIEM outage and recovery | 5-minute interruption while workload continues, followed by 2 minutes of recovery observation | How do local buffering, checkpoints/cursors, and recovery behave? |

### Measurement approach and interpretation

- On Windows, the PowerShell monitoring script queried process performance data through CIM/WMI. CPU values were normalized by the number of logical processors; memory was measured using the process `PrivateBytes` counter and converted to MB.
- On Linux, the Bash monitoring script located the target process and collected CPU and resident set size (RSS) information through `ps`; RSS was converted from KB to MB.
- Reported scenario averages are based on the five runs. Standard deviations are shown where the thesis reports them; selected maximum values are identified separately in the analysis.

**Cross-platform measurement caveat:** Windows `PrivateBytes` and Linux RSS are different memory metrics. The Windows and Linux CPU readings are also obtained through different operating-system interfaces. The figures are therefore most meaningful when comparing the two configurations tested on the same operating system; they should not be treated as a perfectly like-for-like Windows-versus-Linux benchmark.

The thesis describes the Linux journald–UF idle memory figure as `<0.01 MB`. Because the measurement method is described as process-level monitoring of the Splunk forwarder, this unusually small value should be checked against the original CSV data and monitoring script before it is used to make a claim about the forwarder's actual memory footprint. It is retained below only as the value reported in the thesis, not as proof that the complete forwarder consumes virtually no memory.

## Quantitative results

The following tables use the detailed scenario-by-scenario quantitative analysis in the thesis. Values are **mean CPU (%)** and **mean memory (MB)** across five runs, with standard deviation (`±`) where reported. A few figures in the thesis's summary comparison matrix differ slightly from the detailed scenario values (for example, the journald–UF full-load memory summary). To avoid mixing figures from different summaries, this README consistently uses the detailed scenario results; the underlying CSV data should be checked when it becomes available.

### Scenario 1 — Idle baseline

| Collection configuration | CPU (%) | Memory (MB) |
|---|---:|---:|
| Splunk UF — Windows | `1.34 ± 0.04` | `195.97 ± 1.37` |
| NXLog CE — Windows | `0.47 ± 0.06` | `19.02 ± 0.16` |
| rsyslog — Linux | `0.00` | `4.29 ± 0.26` |
| Journald via Splunk UF — Linux | `0.66 ± 0.20` | `<0.01`* |

### Scenario 2 — Full-load injection

| Collection configuration | CPU (%) | Memory (MB) |
|---|---:|---:|
| Splunk UF — Windows | `1.72 ± 0.16` | `197.99 ± 1.43` |
| NXLog CE — Windows | `0.71 ± 0.08` | `19.71 ± 0.08` |
| rsyslog — Linux | `2.85 ± 0.45` | `5.42 ± 0.06` |
| Journald via Splunk UF — Linux | `2.95 ± 1.24` | `192.62 ± 98.5` |

### Scenario 3 — SIEM outage

| Collection configuration | CPU (%) | Memory (MB) |
|---|---:|---:|
| Splunk UF — Windows | `1.87 ± 0.18` | `203.50 ± 0.70` |
| NXLog CE — Windows | `0.52 ± 0.07` | `20.42 ± 0.12` |
| rsyslog — Linux | `3.08 ± 0.07` | `24.43 ± 0.74` |
| Journald via Splunk UF — Linux | `5.47 ± 0.14` | `93.33 ± 0.93` |

`*` The `<0.01 MB` value is reproduced as reported in the thesis and requires validation against the original measurement data before being interpreted as a meaningful process-memory measurement.

During the Splunk UF Windows recovery/flush phase, the thesis reports a temporary CPU peak of **49%** while queued events were being forwarded. For rsyslog, the thesis reports occasional missing events during recovery in the tested setup; it does not provide a numerical event-loss rate. These are lab-specific observations, not universal guarantees about the products.

## Log quality and SIEM integration

The evaluation considered more than CPU and memory. It also examined the structure of the collected events and the effort required to make them useful inside Splunk.

| Configuration | Observed representation | Practical implication in the tested Splunk setup |
|---|---|---|
| Splunk UF — Windows | Structured Windows Event XML (`renderXml`) | Rich event fields were available for parsing without manually written regex extraction in the tested case. |
| NXLog CE — Windows | JSON (`xm_json` / `to_json`) | Structured fields were available; explicit Splunk sourcetype mapping was required for the intended normalization. |
| rsyslog — Linux | Syslog text (RFC 3164-style) | More parsing and normalization work was required in Splunk; line-oriented transport also affected multi-line test records. |
| Journald via Splunk UF — Linux | Structured journal key-value metadata | Journal metadata such as unit and process information was available as fields, reducing manual parsing in the tested setup. |

The thesis also identified differences in filtering and routing: NXLog and rsyslog offered flexible source-side filtering, while the Splunk UF approach favored forwarding events for processing in the central Splunk environment. NXLog and rsyslog could also act as network Syslog collectors in the tested design; the Splunk UF did not provide a native Syslog listener, and journald was used for local system logging rather than as a network Syslog receiver.

## Key findings and decision guidance

The main conclusion is that there is **no single best collection approach for every environment**. The preferred design depends on the platform, endpoint resources, required event detail, SIEM ecosystem, and operational management needs.

- **Windows endpoints with a Splunk-centred environment:** Splunk UF provided structured XML event data and centralized management capabilities in the evaluated setup, but used substantially more baseline memory than NXLog CE.
- **Resource-constrained Windows endpoints:** NXLog CE had a much smaller measured memory footprint in the Windows tests and supported source-side transformation to JSON. Its configuration and management model differed from the Splunk UF approach.
- **Linux systems where low resource use and native Syslog forwarding are priorities:** rsyslog showed the lowest measured Linux memory footprint in the idle and full-load scenarios. Its plain-text Syslog output required more downstream parsing in the tested Splunk setup.
- **Linux systems where structured systemd journal metadata and Splunk integration are priorities:** reading journald through Splunk UF preserved journal metadata, with a higher forwarder memory footprint under full load and distinct buffering behaviour during the outage test.

These are technical decision cues derived from the thesis lab, not universal deployment recommendations. The original thesis translated them into platform-specific recommendations for its practical context with CBER Sàrl-S.

## Work carried out during the thesis

The practical work documented in the thesis included:

- Designing and preparing the virtualized Windows/Linux test environment.
- Configuring the four log collection approaches and connecting operating-system and security-product log sources.
- Developing PowerShell and Bash scripts for resource monitoring and scripted load generation.
- Measuring CPU and memory use across idle, load, and SIEM-outage scenarios.
- Investigating event formats, field extraction, multi-line handling, encoding, filtering, buffering, and recovery behaviour.
- Consolidating quantitative and qualitative observations into a technical comparison matrix and decision guidance.

The current public repository snapshot contains the initial README only. The monitoring scripts, load-generation scripts, original agent configurations, raw CSV files, and screenshots are **not yet included**. They will only be added as reviewed, sanitized artifacts where the original material is available and suitable for public release; this README does not claim that those files are already present.

## Scope and limitations

- The evaluation was performed in a controlled virtual lab using Windows 11 Pro ARM64 and Ubuntu 24.04 LTS ARM64, with Splunk Enterprise as the central destination.
- Results depend on the lab hardware, operating-system versions, configuration, workload, measurement method, and five-run sample used in the thesis.
- Windows and Linux memory metrics are not identical (`PrivateBytes` versus RSS); cross-platform resource comparisons need this caveat.
- The work focused on log collection and forwarding. It was not a full security assessment, penetration test, malware analysis, or enterprise-scale SOC deployment.
- The thesis did not implement a complete detection-engineering or incident-response workflow.
- UberAgent was discussed but not empirically tested. Cloud/container evaluations, attack-simulation frameworks, other SIEM platforms, and SOAR workflows were proposed as future work, not completed results.
- A detailed long-term total-cost-of-ownership study was outside the scope.

## Confidentiality and publication note

This repository presents the academic lab setup and aggregated thesis findings. Lab-specific hostnames, private lab addresses, and transport ports are documented as test-environment details. **No customer data, customer identifiers, production credentials, private keys, non-public internal infrastructure details, or unredacted operational logs should be published.** Any configuration or screenshot added later must be reviewed for confidential company or customer information before it is committed.

## Further work identified in the thesis

The thesis identified several possible extensions: evaluate UberAgent if a suitable license becomes available; extend testing to container and cloud environments; use controlled attack-simulation frameworks to assess telemetry coverage; and compare vendor-independent collectors with additional SIEM/SOAR platforms. These remain future-work ideas and are not presented as completed parts of this Bachelor thesis.
