# Limitations and Future Work

## 1. Purpose

This document describes the scope and limitations of the Bachelor thesis evaluation and records the extensions proposed in its outlook.

The distinction is important:

- **Completed work** refers to the four log-collection configurations and three test scenarios evaluated in the thesis.
- **Future work** refers to investigations proposed for later projects. These items have not been completed as part of the thesis.

The evaluation was conducted in an academic lab environment using Splunk Enterprise as the central log receiver. Its conclusions apply to the tested configurations and conditions. They should not be interpreted as a universal ranking of log collectors or as proof of production readiness.

## 2. Limitations of the Completed Evaluation

### 2.1 Lab Environment

The practical evaluation used virtual machines on an Apple M4 ARM64 host:

- Windows 11 Pro ARM64
- Ubuntu 24.04 LTS ARM64
- Splunk Enterprise as the central SIEM receiver

The thesis therefore evaluates these configurations in a controlled virtual lab, not across physical endpoint hardware or a representative enterprise-wide fleet.

Results may differ with other processor architectures, operating-system versions, hypervisors, hardware resources, and network conditions.

### 2.2 Platform-Specific Configurations

The four evaluated configurations were:

- Splunk Universal Forwarder on Windows
- NXLog Community Edition on Windows
- rsyslog on Linux
- systemd-journald collected through Splunk Universal Forwarder on Linux

They were not all run on the same operating system or through identical collection mechanisms.

The comparison is consequently between practical configurations in their respective environments, rather than a perfectly controlled comparison of interchangeable agents on identical endpoints.

### 2.3 Resource-Metric Comparability

The monitoring approach used Windows process `PrivateBytes` and Linux resident set size (RSS).

These metrics represent different aspects of memory usage and are not strictly equivalent. Cross-platform memory comparisons should therefore be treated cautiously; comparisons within the same operating system are more directly meaningful.

The detailed results report an idle memory value below 0.01 MB for journald plus UF. This unusually low value should be checked against the original measurement output and monitoring script before it is interpreted as the configuration's actual memory footprint.

### 2.4 Workload and Sampling

The thesis used scripted workload generation and periodic resource sampling.

The practical test plan covered three scenarios:

1. Idle baseline
2. Continuous workload injection
3. SIEM interruption followed by a recovery observation

Each scenario was repeated five times per collector configuration.

This provides a defined basis for comparison, but the results remain bounded by the selected event sources, generated workloads, sampling interval, run count, and test duration.

They do not establish behaviour for every possible event rate, burst pattern, event size, or endpoint workload.

### 2.5 Resilience-Test Boundaries

The outage scenario examined a bounded interruption and a subsequent recovery period.

It does not cover every failure mode that may occur in production, such as:

- Prolonged SIEM outages
- Repeated network interruptions
- Abrupt power loss
- Disk exhaustion
- Sustained queue saturation

The observed behaviour must not be interpreted as a guarantee that no events can be lost.

The thesis reports occasional event loss around a rsyslog restart window in the tested setup, but does not establish a general event-loss rate.

### 2.6 Result Reproducibility

Some figures differ slightly between detailed result sections and the thesis summary matrix.

For example, the detailed full-load result for journald plus UF reports approximately 192.62 MB, while the summary matrix reports approximately 193.16 MB.

This repository documentation retains the detailed quantitative values where applicable and does not attempt to reconcile differences without the original run-level measurement files.

The original scripts and CSV outputs should be made available before anyone attempts an independent recalculation.

### 2.7 Detection Effectiveness Was Not Evaluated

The practical work focused on:

- Log collection and forwarding
- Resource consumption
- Data visibility and log quality
- Configuration and administration
- SIEM integration
- Behaviour during an SIEM interruption

It did not measure the detection accuracy of Microsoft Defender, ClamAV, or Suricata.

It also did not evaluate alert precision, false-positive rates, incident triage, or response effectiveness.

Their logs were used as input sources for the collection tests. The presence of these tools in the lab should not be interpreted as an evaluation of their detection capabilities.

### 2.8 UberAgent Was Not Included in Practical Tests

UberAgent was discussed in the thesis but excluded from the practical evaluation because a suitable test licence was not available.

It therefore has no measured resource-consumption or resilience results in this comparison.

## 3. Future Work Proposed in the Thesis

The thesis outlook identifies the following extensions. They are proposals, not completed results.

### 3.1 Practical Evaluation of UberAgent

If a suitable evaluation licence becomes available, UberAgent could be added to the lab and tested using the same general procedure as the other configurations.

The proposed investigation would measure the resource cost of collecting deeper kernel metrics and User Experience Monitoring (UXM) data.

It would also assess whether the additional telemetry justifies the licensing and hardware overhead compared with Splunk Universal Forwarder.

The thesis estimates approximately **3–5 person-days** for this follow-up evaluation, including test setup, repeated measurements across the three scenarios, and data analysis.

### 3.2 Container and Cloud Environments

The thesis proposes extending the test environment beyond conventional Windows and Ubuntu virtual machines to Docker and Kubernetes environments.

Potential questions include:

- How reliably can the collectors capture short-lived container logs?
- How does log routing behave when containers are started and stopped dynamically?
- What resource overhead is introduced in containerised environments?

The thesis estimates approximately **5–8 person-days** for the design and setup of a virtual Docker/Kubernetes cluster and the associated routing and load tests.

### 3.3 Attack-Simulation Workloads

The existing lab tests used scripts to generate standardised events and multiline text workloads.

The thesis proposes replacing or supplementing these synthetic workloads with controlled attack simulations using frameworks such as:

- Atomic Red Team
- Caldera

A future test could examine whether relevant telemetry for techniques such as credential dumping or privilege escalation reaches the SIEM with sufficient completeness and detail.

This would assess log visibility for selected test activities. It would be a separate step from validating the detection effectiveness of any security product.

The thesis estimates approximately **4–6 person-days** for integrating a simulation framework, preparing test playbooks, and analysing the resulting log detail.

### 3.4 Multi-SIEM and SOAR Integration

Splunk Enterprise was used as the central receiver in the thesis.

The outlook proposes evaluating vendor-independent collectors such as NXLog and rsyslog with other SIEM platforms, including:

- Microsoft Sentinel
- IBM QRadar

A follow-up could compare the administrative effort required for parsing and normalisation in those platforms.

It could also examine whether collected events can be used in basic SOAR playbooks to support faster incident response.

The thesis estimates approximately **6–10 person-days** for this multi-SIEM evaluation, including cloud test instances, parser work, and basic SOAR integration.

## 4. Additional Reproducibility and Documentation Work

The following repository improvements are practical documentation and reproducibility tasks. They should only be completed when the original artefacts are available and verified.

- Add the original PowerShell and Bash monitoring scripts.
- Add the original workload-generation scripts.
- Publish sanitised collector configurations.
- Publish aggregated measurement data and explain the metrics.
- Recalculate reported statistics from the original run-level data.
- Verify the journald-plus-UF idle memory result.
- Clearly document software versions, test conditions, and configuration differences.

Do not create placeholder scripts or fabricated CSV files.

Do not reconstruct a configuration and present it as the original thesis artefact.

Before publication, inspect files for credentials, secrets, private keys, customer information, and non-public corporate data.

## 5. Scope and Transparency

This repository documents an academic evaluation conducted in a lab environment in the context of a Bachelor thesis with CBER Sàrl-S.

The lab details and aggregated results are not production network information.

The repository should continue to distinguish clearly between:

- Work performed and described in the thesis
- Original artefacts that are actually included and can be inspected
- Proposed future work that has not yet been carried out

The thesis PDF itself is not included in this repository. Any additional material should only be published where the necessary rights and permissions are in place.

## 6. Conclusion

The thesis provides a comparative snapshot of four log-collection configurations under defined lab conditions.

Its value lies in the documented methodology, observed trade-offs, configuration analysis, and recommendations made in that context.

Further work is needed to broaden the environments, workloads, resilience tests, and SIEM integrations.

Until those investigations are performed, the findings should not be presented as a universal product ranking, a production deployment certification, or an assessment of security detection effectiveness.
