# Performance Results

## 1. Purpose and scope

This document summarises the quantitative resource measurements reported in the Bachelor thesis project *System Monitoring with Agents and SIEM: Comparative Analysis and Evaluation of Market-Available Log Agents within a SIEM Architecture*.

Four collection configurations were measured in the ARM64 lab:

1. Splunk Universal Forwarder on Windows 11 Pro ARM64;
2. NXLog Community Edition on Windows 11 Pro ARM64;
3. rsyslog on Ubuntu 24.04 LTS ARM64;
4. systemd-journald read by Splunk Universal Forwarder on Ubuntu 24.04 LTS ARM64.

The figures below are the aggregated values reported in the thesis. They are not a substitute for the original timestamped CSV samples. This document does not claim independently to reproduce or recompute the measurements.

## 2. How to read the results

- Each scenario was repeated in **five independent runs per collector configuration**.
- Monitoring scripts sampled CPU and memory every **two seconds**.
- Unless otherwise stated, values are the **mean across the five runs ± standard deviation**.
- A reported maximum is the highest individual value observed across the five runs, where the thesis explicitly provides one.
- Memory values are process-level measurements: Windows uses `PrivateBytes`, while Linux uses process RSS.

> **Cross-platform comparison caveat:** `PrivateBytes` and RSS are different memory metrics. In addition, the CPU measurements are collected through different operating-system interfaces. The results are most directly useful for comparing configurations on the same platform; Windows-versus-Linux rankings should be treated as indicative rather than strictly like-for-like.

## 3. Scenario 1 — Idle baseline

**Run duration:** 10 minutes per run, with no external workload injection.

| Configuration | Mean CPU | Mean memory | Reported maximum CPU | Reported maximum memory |
|---|---:|---:|---:|---:|
| Splunk UF — Windows | 1.34% ± 0.04% | 195.97 ± 1.37 MB | 26.00% | 204.91 MB |
| NXLog CE — Windows | 0.47% ± 0.06% | 19.02 ± 0.16 MB | 8.50% | 19.66 MB |
| rsyslog — Linux | 0.00% | 4.29 ± 0.26 MB | Not stated | 4.68 MB |
| Journald + Splunk UF — Linux | 0.66% ± 0.20% | <0.01 MB* | 1.50% | Not stated |

The Windows Splunk Universal Forwarder had the highest reported idle memory use among the tested processes. NXLog used substantially less memory on the Windows endpoint. On Linux, rsyslog had a low measured baseline, while the Journald + UF configuration had a reported CPU mean of 0.66%.

*The thesis states that the Linux `splunkd` process was measured for this configuration and reports memory below 0.01 MB at idle. This should **not** be interpreted as the total memory footprint of the complete journald-plus-forwarder collection path. The underlying CSV and monitoring script should be checked before treating this unusually small process value as a reliable footprint figure.*

## 4. Scenario 2 — Continuous workload injection

**Run duration:** 10 minutes per run, with continuous workload generation on the relevant endpoint.

| Configuration | Mean CPU | Mean memory | Reported maximum CPU | Reported maximum memory |
|---|---:|---:|---:|---:|
| Splunk UF — Windows | 1.72% ± 0.16% | 197.99 ± 1.43 MB | 20.50% | 205.23 MB |
| NXLog CE — Windows | 0.71% ± 0.08% | 19.71 ± 0.08 MB | 18.00% | 20.02 MB |
| rsyslog — Linux | 2.85% ± 0.45% | 5.42 ± 0.06 MB | 3.20% | 5.52 MB |
| Journald + Splunk UF — Linux | 2.95% ± 1.24% | 192.62 ± 98.53 MB** | 4.60% | 309.93 MB |

The thesis reports that the Windows Splunk UF memory mean remained close to its idle level during the workload test. NXLog also remained low in memory use, with a small increase compared with idle. Rsyslog used little memory in the tested Linux workload. Journald + UF showed a much larger memory mean and variability during this scenario, with a reported maximum of 309.93 MB.

**The detailed narrative on the workload results reports a standard deviation of 98.53 MB. The chart label shows 98.52 MB, while the summary comparison matrix later in the thesis gives a slightly different mean and CPU value. The detailed scenario narrative values are used in this table; the discrepancy is recorded in Section 7 rather than silently reconciled.**

## 5. Scenario 3 — SIEM network outage and recovery

**Run sequence:** five minutes with the network path to Splunk interrupted while workload generation continued, followed by a two-minute reconnection/flush observation.

| Configuration | Mean CPU during outage | Mean memory during outage | Reported maximum CPU | Reported maximum memory |
|---|---:|---:|---:|---:|
| Splunk UF — Windows | 1.87% ± 0.18% | 203.50 ± 0.70 MB | Not stated for outage | 210.94 MB |
| NXLog CE — Windows | 0.52% ± 0.07% | 20.42 ± 0.12 MB | 9.00% | 21.30 MB |
| rsyslog — Linux | 3.08% ± 0.07% | 24.43 ± 0.74 MB | 3.30% | 33.10 MB |
| Journald + Splunk UF — Linux | 5.47% ± 0.14% | 93.33 ± 0.93 MB | 5.70% | 98.30 MB |

The thesis describes different recovery behaviours:

- **Splunk UF on Windows:** memory use increased during the interruption. During the subsequent flush phase, CPU temporarily peaked at **49.00%** as queued data was transmitted after connectivity returned.
- **NXLog CE:** the thesis describes the collector retaining read-position information (`SavePos TRUE`) and resuming transmission after reconnection. Its measured memory mean during the outage was 20.42 MB.
- **rsyslog:** memory use rose to a mean of 24.43 MB during the interruption. The thesis reports occasional packet/event loss during the recovery window in this particular setup, but does not provide a numerical loss rate.
- **Journald + Splunk UF:** the thesis describes resumption through the Journald cursor mechanism. The reported mean memory during the outage was 93.33 MB, with a mean CPU use of 5.47%.

These observations describe the tested lab configuration and outage procedure; they should not be generalised to every deployment or queue configuration of the products.

## 6. Main observations from the measured scenarios

- **Windows resource use:** NXLog CE showed a substantially lower measured process memory footprint than Splunk UF in the tested Windows setup, both at idle and under continuous workload.
- **Linux idle and workload memory:** rsyslog showed low measured process memory in the idle and workload scenarios. Its memory use increased during the simulated SIEM outage.
- **Splunk UF buffering:** the Windows UF memory mean rose from 195.97 MB at idle to 203.50 MB during the outage. The thesis also reports a temporary 49.00% CPU peak during the recovery flush.
- **Journald + UF variability:** the full-load memory result had a large standard deviation (98.53 MB in the detailed text) and a reported maximum of 309.93 MB. This variability should remain visible when interpreting the result.
- **Recovery observation for rsyslog:** occasional packet/event loss was reported in the tested recovery window, but the thesis does not quantify the amount of loss.

The results concern collector process resource use and observed log-collection/forwarding behaviour. They do **not** establish detection efficacy, alert accuracy, or the security effectiveness of Windows Defender, ClamAV, Suricata, or Splunk detections.

## 7. Source-level discrepancies and items to verify

The thesis contains small differences between detailed scenario results, chart labels, and the summary comparison matrix. This document preserves the detailed scenario narrative as the primary reference and lists the differences here:

| Metric | Detailed scenario text / chart | Summary matrix | Documentation treatment |
|---|---|---|---|
| Journald + UF, full-load CPU mean | 2.95% ± 1.24% (detailed text and chart) | Approximately 2.94% | Use 2.95%; flag the matrix difference. |
| Journald + UF, full-load memory mean | 192.62 MB; SD 98.53 MB in text and 98.52 MB on chart | Approximately 193.16 MB | Use 192.62 MB ± 98.53 MB from the detailed narrative; verify against raw CSV before publication as a definitive figure. |
| Journald + UF, outage memory mean | 93.33 ± 0.93 MB | Approximately 93.34 MB | Use the detailed scenario value, 93.33 MB. |
| Splunk UF Windows, outage memory mean | 203.50 ± 0.70 MB | Approximately 203.51 MB | Use the detailed scenario value, 203.50 MB. |
| Splunk UF Windows, full-load memory mean | 197.99 ± 1.43 MB | Approximately 197.98 MB | Use the detailed scenario value, 197.99 MB. |

There is also a narrative mismatch in the outage discussion: the text describes a buffer reserve of around 200 MB for Journald + UF, while the detailed measured mean memory value for that configuration during the outage is 93.33 MB. This document reports the measured value and does not attempt to explain or reconcile the difference.

Before presenting the Journald + UF idle memory value or the above discrepant figures as final benchmark claims, compare them with the original CSV files and the corresponding monitoring script. Those raw artefacts are not included in the initial repository snapshot.

## 8. Reproducibility and interpretation limits

- The results in this document are aggregated thesis values. The initial repository snapshot did not include the original measurement CSV files or monitoring/load-generation scripts.
- The workload was described as a continuous or maximum-rate injection, but the result tables do not provide a numeric events-per-second throughput figure. No EPS benchmark is claimed here.
- The outage result for rsyslog records occasional loss qualitatively; no percentage or event count is provided.
- Measurements are tied to the specific ARM64 virtual lab, resource allocations, collector versions/configurations, workload scripts, and test durations used in the thesis.
- The study did not test the detection effectiveness of the endpoint security tools or the SIEM's correlation rules.

For a fully reproducible public benchmark, the repository would need the original scripts and sanitised aggregated/raw measurement data, subject to review and confirmation that they are suitable for release.

## 9. Source

All results and test descriptions in this document are transcribed from the quantitative evaluation and integrated comparison sections of the Bachelor thesis, principally the idle, full-load, and SIEM-outage results and the comparison matrix. No new experiment or recalculation is introduced in this document.
