# Resource Metrics Charts

This directory contains charts redrawn from the quantitative evaluation in the Bachelor thesis. The values shown are the aggregate values reported in the thesis, not reconstructed raw time-series data.

## Scenarios

| Scenario | Measurement conditions |
|---|---|
| Scenario 1 — Idle baseline | 10-minute idle measurement |
| Scenario 2 — Full-load injection | 10-minute continuous full-load injection |
| Scenario 3 — SIEM outage | 5-minute network outage, followed by a 2-minute flush observation |

## Charts

### Scenario 1 — Idle baseline

- [CPU — Windows](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/idle-scenario/cpu-idle-windows.png) · [CPU — Linux](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/idle-scenario/cpu-idle-linux.png)
- [Memory — Windows](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/idle-scenario/memory-idle-windows.png) · [Memory — Linux](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/idle-scenario/memory-idle-linux.png)

### Scenario 2 — Full-load injection

- [CPU — Windows](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/full_load-scenario/cpu-full_load-windows.png) · [CPU — Linux](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/full_load-scenario/cpu-full_load-linux.png)
- [Memory — Windows](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/full_load-scenario/memory-full_load-windows.png) · [Memory — Linux](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/full_load-scenario/memory-full_load-linux.png)

### Scenario 3 — SIEM outage

- [CPU — Windows](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/siem_outage-scenario/cpu-siem_outage-windows.png) · [CPU — Linux](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/siem_outage-scenario/cpu-siem_outage-linux.png)
- [Memory — Windows](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/siem_outage-scenario/memory-siem_outage-windows.png) · [Memory — Linux](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/assets/charts/siem_outage-scenario/memory-siem_outage-linux.png)

Each chart is also available as SVG for scalable rendering. `resource-metrics.csv` contains the source-derived aggregate values and notes used to draw the figures.

## Interpretation and limitations

- Charts are separated by operating system. The thesis uses different CPU measurement paths: Windows uses `Win32_PerfFormattedData_PerfProc_Process` with `PercentProcessorTime` normalized by the number of logical processors, while Linux uses `ps %CPU`. The Linux `ps %CPU` value represents CPU time averaged over the process lifetime; the two-second polling interval does not turn it into an instantaneous two-second CPU sample ([Linux `ps(1)` manual](https://man7.org/linux/man-pages/man1/ps.1.html)).
- Memory charts are also separated by operating system. Windows memory is measured using `PrivateBytes`; Linux memory is measured using RSS. Both are reported in MB in the thesis, but they are different memory metrics and must not be interpreted as strictly equivalent.
- The Linux journald configuration measures the `splunkd` process that reads journald, not a standalone journald collector process.
- Bars represent reported averages. Diamond markers represent reported peaks or maxima where the thesis provides them. Missing maxima are left unmarked rather than estimated.
- In Scenario 3, the Windows Splunk Universal Forwarder reached a reported CPU peak of 14.50% during the separate two-minute flush phase after network restoration. This value is deliberately not plotted as a peak during the five-minute outage.
- The idle Scenario 1 journald/Splunk UF memory value is reported as below 0.01 MB. The corresponding plotted bar is effectively zero and the label preserves the reported threshold.

## Source

Bachelor thesis, *Systemüberwachung mit Agenten und SIEM: vergleichende Analyse und Evaluation marktgängiger Log-Agenten innerhalb einer SIEM-Architektur*.
