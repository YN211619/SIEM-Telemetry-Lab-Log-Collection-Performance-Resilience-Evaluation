# Resilience and Recovery Behaviour

## 1. Purpose

This document records how the four log-collection configurations behaved during the SIEM-availability interruption performed in the Bachelor thesis laboratory. The scope is limited to log forwarding, buffering or queueing behaviour, and recovery after the receiving SIEM became available again.

The observations describe this specific test environment. They should not be interpreted as universal guarantees for the products or as a production availability assessment.

## 2. Test scenario

The resilience scenario consisted of:

1. Maintaining the configured log workload while interrupting the SIEM receiving service for five minutes.
2. Restoring SIEM availability while the workload continued.
3. Observing the subsequent recovery and queue-flushing period for two minutes.

The scenario was repeated five times for each collector configuration. Resource measurements were sampled every two seconds. The collector configurations were evaluated separately rather than running all agents simultaneously on one endpoint.

The test focused on whether events could be retained or queued during the interruption and how forwarding behaved after connectivity returned. It did not establish a general delivery guarantee under every possible failure mode.

## 3. Observed behaviour by configuration

### 3.1 Windows: Splunk Universal Forwarder

During the SIEM interruption, the Windows Splunk Universal Forwarder accumulated data in its local in-memory queue. The detailed results report average resource usage during the outage of **1.87% CPU** and **203.50 MB RAM**.

During the recovery/flush phase, a temporary CPU peak of up to **49%** was observed. This indicates that forwarding queued data after service restoration can create a short-lived resource spike in the tested setup.

The thesis does not provide a quantified event-loss rate for this configuration. The observed queueing behaviour should not be treated as proof against data loss in all circumstances, particularly where process restarts, host failures, or queue limits are involved.

### 3.2 Windows: NXLog Community Edition

NXLog retained file/event read-position information using the tested `SavePos TRUE` configuration. During the outage, the thesis describes the collector as preserving its event/file handles and read-position state so that processing could continue after the destination became available again.

The reported average resource usage during the outage was **0.52% CPU** and **20.42 MB RAM**.

These findings apply to the tested configuration and input types. They do not establish that every NXLog input module, output module, or queue configuration has identical recovery behaviour.

### 3.3 Linux: rsyslog

During the interruption, rsyslog used its configured queueing and forwarding path. The thesis reports occasional packet/event loss around the restart/recovery window in this particular setup.

The reported average resource usage during the five-minute outage was **3.08% CPU** and **24.43 MB RAM**. The thesis does not provide a numerical loss rate, so the amount of missing data cannot be quantified from the reported results.

This observation should be read as a limitation of the tested configuration and test conditions, not as a general statement that rsyslog necessarily loses messages during SIEM outages. Queue type, queue limits, disk-assisted buffering, retry settings, and destination behaviour can affect results; this document does not claim that alternative settings were tested.

### 3.4 Linux: systemd-journald read by Splunk Universal Forwarder

The Splunk Universal Forwarder read journal data using the Splunk NIX add-on/journald input. The thesis describes the journald cursor and the forwarder's buffering as mechanisms used to resume collection/forwarding after the interruption.

The reported average resource usage during the outage was **5.47% CPU** and **93.33 MB RAM**.

The result is specific to the tested journald-plus-forwarder integration. It should not be generalized to all journald retention policies, journal storage limits, or Universal Forwarder queue configurations.

## 4. Quantitative results during the outage

The following values are the detailed results reported for the five-minute interruption scenario:

| Collector configuration | Average CPU | Average RAM |
|---|---:|---:|
| Splunk Universal Forwarder (Windows) | 1.87 ± 0.18% | 203.50 ± 0.70 MB |
| NXLog Community Edition (Windows) | 0.52 ± 0.07% | 20.42 ± 0.12 MB |
| rsyslog (Linux) | 3.08 ± 0.07% | 24.43 ± 0.74 MB |
| journald + Splunk Universal Forwarder (Linux) | 5.47 ± 0.14% | 93.33 ± 0.93 MB |

Windows memory was measured as process `PrivateBytes`, whereas Linux memory was measured as process RSS. These are different metrics and should not be treated as directly equivalent. Comparisons are most meaningful within the same operating-system measurement method.

## 5. Interpretation

The outage test highlights different operational trade-offs:

- The tested Windows Universal Forwarder configuration showed local buffering, followed by a noticeable CPU burst while queued data was forwarded.
- The tested NXLog configuration retained read-position information and showed comparatively low resource use during the interruption.
- The tested rsyslog setup showed occasional loss around the recovery window, but the thesis did not quantify that loss.
- The journald-plus-Universal-Forwarder setup relied on journal cursor handling and forwarder buffering, with higher CPU use during the interruption than the other tested configurations.

These observations can inform configuration choices, but they are not a substitute for validating queue settings, storage capacity, retry behaviour, retention, and recovery under the expected production workload.

## 6. Limitations

- The outage was a controlled laboratory interruption, not a prolonged production incident.
- The interruption lasted five minutes, followed by a two-minute recovery observation; longer outages were not established by this scenario.
- The thesis reports no numerical event-loss rate for the observed rsyslog loss.
- The tests do not prove end-to-end exactly-once delivery, nor do they cover every failure mode such as endpoint power loss, disk exhaustion, collector crashes, or corrupted local queues.
- The Windows and Linux memory metrics differ (`PrivateBytes` versus RSS), limiting direct cross-platform comparison.
- Detailed numerical results are reproduced from the thesis. Original raw measurement CSV files are not included in the initial repository snapshot, so independent recalculation is not currently possible from the repository alone.

## 7. Practical follow-up considerations

For a production deployment, resilience should be validated against the actual event rate and outage objectives. Relevant checks include:

- defining acceptable maximum log-delivery delay and data-loss objectives;
- reviewing in-memory and disk-assisted queue settings and their capacity limits;
- checking retry and back-pressure behaviour when the SIEM is unavailable;
- verifying source retention and cursor/checkpoint persistence across collector restarts;
- monitoring queue depth, dropped-event counters, disk usage, and recovery time;
- testing both SIEM-service interruption and network interruption separately.

These are recommendations for future validation, not additional experiments claimed by the Bachelor thesis.

## 8. Source and scope

This document summarizes the resilience experiment and its reported observations from the Bachelor thesis. It does not include customer operational logs, credentials, or production network details. The hostnames and addresses documented elsewhere in this repository refer to the academic test laboratory.
