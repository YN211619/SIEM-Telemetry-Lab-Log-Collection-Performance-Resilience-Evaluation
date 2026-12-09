# Methodology

## 1. Purpose and scope

This document describes the experimental method used in the Bachelor thesis project *System Monitoring with Agents and SIEM: Comparative Analysis and Evaluation of Market-Available Log Agents within a SIEM Architecture*.

The study compared four log-collection configurations in a controlled ARM64 lab. It combined:

- quantitative measurements of collector CPU and memory consumption;
- controlled workload and SIEM-connectivity tests;
- qualitative review of configuration, administration, lifecycle management, and integration characteristics.

The experiments evaluate log collection and forwarding behaviour. They do **not** measure the detection accuracy of Windows Defender, ClamAV, Suricata, or the SIEM itself.

## 2. Experimental workflow

The practical work followed four sequential phases:

1. **Lab infrastructure:** prepare the host, isolated virtual network, Windows and Linux endpoints, central Splunk Enterprise instance, and workload sources.
2. **Collector configuration:** install and configure the four collection candidates according to the defined test inputs and forwarding paths.
3. **Data collection and measurement:** conduct the qualitative administrative audit and run the three quantitative test scenarios.
4. **Integrated evaluation:** combine resource measurements, observed collection behaviour, log-format characteristics, and administrative findings into a comparative assessment.

To reduce interference between collectors, they were tested sequentially or on isolated cloned systems rather than running multiple candidates concurrently on the same endpoint.

## 3. Qualitative administrative audit

The qualitative audit complemented the resource measurements. It was based on vendor documentation and practical installation and removal tests in the lab.

The comparison considered five areas:

- **Architecture and commercial conditions:** licensing models, support options, and financial considerations.
- **Lifecycle management:** deployment and removal effort, integration with software-distribution processes, and endpoint clean-up.
- **Configuration and scripting:** effort required to add sources and the ability to filter or transform data before forwarding.
- **Governance and TLS certificate rollout:** central configuration control and the handling or automation of certificate deployment and rotation.
- **Future and specialised architectures:** suitability for container-related environments and use as a network Syslog collector.

These are qualitative findings from the scope of this evaluation; they should not be interpreted as universal product rankings.

## 4. Quantitative measurement setup

### 4.1 Sampling and output

Separate background monitoring scripts were used on Windows and Linux. They ran independently of the log collectors, sampled CPU and memory usage at a fixed **two-second interval**, and wrote the observations to CSV files with timestamps.

The monitoring approach avoided repeated graphical queries and used operating-system performance interfaces to keep measurement overhead low.

### 4.2 Windows measurements

On Windows 11 Pro, the PowerShell monitor queried `Win32_PerfFormattedData_PerfProc_Process` through `Get-CimInstance` and selected the relevant collector process instances (for example, `splunkd` or `nxlog`).

- **CPU:** process `PercentProcessorTime` values were summed and divided by the number of logical CPU cores.
- **Memory:** `PrivateBytes` was converted from bytes to megabytes by dividing by 1,048,576.

The resulting timestamped observations were written to a Windows CSV output file.

### 4.3 Linux measurements

On Ubuntu 24.04 LTS, the Bash monitor used `pgrep` to identify the collector process IDs and `ps` to retrieve process statistics.

- **CPU:** the process CPU percentage reported by `ps` was recorded.
- **Memory:** the process Resident Set Size (RSS), reported in kilobytes, was divided by 1,024 to produce megabytes.

The observations were appended to a Linux CSV output file.

> **Cross-platform metric limitation:** Windows `PrivateBytes` and Linux RSS are different memory measures. Their values are useful for comparing collectors within the same operating-system platform, but they are not strictly equivalent measurements for direct Windows-versus-Linux ranking.

## 5. Quantitative test scenarios

Each collector configuration was evaluated in three controlled scenarios. Each scenario was independently repeated **five times per configuration**.

### 5.1 Scenario 1 — Idle baseline

**Duration:** 10 minutes per run.

No external workload was injected during this scenario. CPU and memory usage were monitored to establish a baseline for each collector under idle conditions.

The baseline provides a reference for interpreting the additional resource use observed during workload and outage tests.

### 5.2 Scenario 2 — Continuous workload injection

**Duration:** 10 minutes per run.

Platform-specific scripts generated sustained event activity through multiple operating-system channels. The workload was designed to exercise collection paths and handling of different log characteristics, including event records, file monitoring, multiline content, and character encoding.

**Windows workload characteristics included:**

- generation of Windows security events associated with account and authentication activity;
- PowerShell Script Block Logging activity (including Event ID 4104);
- repeated test registry modifications that generated audit activity;
- multiline test records written to a monitored file using UTF-16 LE encoding and German umlaut characters;
- performance-counter activity.

**Linux workload characteristics included:**

- repeated messages injected through `logger` into the `local5` and `local6` Syslog facilities;
- authentication-related `auth.notice` messages used to represent repeated SSH authentication activity;
- multiline, nested JSON records written to a monitored test file;
- German umlaut characters in test data to exercise character handling.

The workload generators ran continuously during the measurement window. CPU and memory monitoring continued at the same two-second interval.

### 5.3 Scenario 3 — SIEM connectivity interruption and recovery

**Interruption:** 5 minutes.  
**Recovery observation:** 2 additional minutes.

The workload generators from the full-load scenario continued to run while the network connection between the endpoint and the central Splunk instance was interrupted. The network interface was disabled at operating-system level, leaving local event sources and collector processes active.

After the five-minute interruption, network connectivity was restored and the subsequent two-minute period was observed. This allowed the evaluation to examine collector buffering or caching behaviour, resource consumption during the interruption, and the handling of queued data after connectivity returned.

The interruption was applied at the virtual-machine network interface rather than by stopping the collector process.

## 6. Data treatment and interpretation

The monitoring scripts produced timestamped CSV observations. The thesis reports scenario results using averages across the five independent runs and standard deviations where provided. Peak or transient observations, such as activity during recovery, are treated separately from scenario averages when reported.

The interpretation combines:

- CPU and memory consumption under idle, workload, and outage conditions;
- observed behaviour during the loss and restoration of SIEM connectivity;
- log structure, parsing and field availability;
- administrative and integration characteristics from the qualitative audit.

The results are specific to the tested lab configuration, ARM64 virtual machines, selected event sources, collector versions/configurations, and workload scripts. They should not be treated as guaranteed performance figures for other hardware, operating systems, event rates, or production environments.

## 7. Reproducibility and artifact availability

The thesis describes the monitoring and workload-generation scripts and the CSV-based measurement process. However, the initial public repository package documented in the project README did not yet contain the original scripts, raw CSV files, or screenshots.

Until those original artifacts are added and checked, this repository document describes the method as reported in the thesis; it does not claim that the complete experiment can already be reproduced from the repository alone. No replacement scripts, synthetic measurements, or reconstructed raw datasets are presented as original experimental artifacts.

## 8. Source

This methodology is based on the Bachelor thesis, particularly:

- Vorgehensweise: experimental workflow and phase structure.
- resource-monitoring scripts and metric collection.
- qualitative audit and the three quantitative scenarios.

