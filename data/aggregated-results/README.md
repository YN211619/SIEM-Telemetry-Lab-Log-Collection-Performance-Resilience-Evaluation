# Aggregated Measurement Results

## 1. Purpose

This directory contains aggregated resource-consumption results from the Bachelor thesis project:

**System Monitoring with Agents and SIEM: Comparative Analysis and Evaluation of Market-Available Log Agents within a SIEM Architecture.**

The data summarises the resource consumption observed during the practical evaluation of four log-collection configurations in an academic lab environment.

The results are intended to support the comparison documented in this repository. They are not raw measurement data and should not be interpreted as production benchmarks.

## 2. Files

| File | Description |
|---|---|
| `resource-consumption-summary.csv` | Aggregated CPU and memory measurements for the four collector configurations across three test scenarios. |

Only aggregated values reported in the thesis are included. Individual measurements from the five test runs are not provided in this file.

## 3. Evaluated Configurations

The dataset covers the following configurations:

| Collector | Platform |
|---|---|
| Splunk Universal Forwarder | Windows 11 Pro ARM64 |
| NXLog Community Edition | Windows 11 Pro ARM64 |
| rsyslog | Ubuntu 24.04 LTS ARM64 |
| systemd-journald via Splunk Universal Forwarder | Ubuntu 24.04 LTS ARM64 |

The configurations were evaluated in their respective operating-system environments. They were not all tested on an identical platform.

## 4. Test Scenarios

Three scenarios are represented in the CSV file:

| Scenario identifier | Description |
|---|---|
| `idle_baseline` | Resource consumption under idle conditions, without external workload injection. |
| `full_load` | Resource consumption during continuous workload injection. |
| `siem_outage` | Resource consumption during the simulated SIEM interruption. |

Each scenario was repeated five times per collector configuration.

The CSV contains the aggregated results of these repetitions.

## 5. CSV Column Definitions

| Column | Meaning |
|---|---|
| `scenario` | Scenario identifier. |
| `collector` | Evaluated collector or collection configuration. |
| `platform` | Operating system and architecture. |
| `cpu_mean_percent` | Average CPU utilisation reported for the scenario. |
| `cpu_peak_percent` | CPU peak explicitly reported for that scenario; blank when not stated. |
| `cpu_flush_peak_percent` | CPU peak explicitly reported during the post-restoration flush phase; kept separate from the outage period. |
| `memory_mean_mb` | Average process memory reported in MB. The literal `<0.01` is retained where the thesis reports a value below that threshold. |
| `memory_max_mb` | Maximum memory explicitly reported; blank when no maximum is stated. |
| `memory_metric` | `PrivateBytes` on Windows or RSS on Linux. |
| `measurement_runs` | Number of independent runs stated for the evaluation. |
| `measurement_duration` | Duration of the measurement phase represented by the row. |
| `notes` | Important scope qualifications about the reported value. |

An empty standard-deviation field means that the value was not reported in the corresponding detailed results. It must not be interpreted as zero.

## 6. Measurement and Interpretation Notes

### CPU utilisation

CPU values are expressed as percentages.

On Windows, CPU utilisation was obtained through CIM/WMI process performance data and normalised by the number of logical processors.

On Linux, process CPU utilisation was obtained using standard process-monitoring commands.

### Memory consumption

The memory metrics differ between operating systems:

- Windows: `PrivateBytes`
- Linux: Resident Set Size (RSS)

These metrics do not represent exactly the same memory measurement.

Consequently, comparisons within the same operating system are more directly meaningful than comparisons between Windows and Linux.

### Special values

The idle memory result for systemd-journald via Splunk Universal Forwarder is reported as `<0.01 MB` in the thesis.

This value is reproduced as reported and should be verified against the original measurement files before being treated as a precise memory measurement.

Empty standard-deviation fields indicate unavailable reported values, not zero variability.

## 7. Data Provenance

The values originate from the quantitative results presented in the Bachelor thesis.

The CSV is a transcription of the reported aggregated results.

Where detailed result sections and the thesis summary matrix contain slightly different values, this dataset follows the detailed quantitative results.

The original monitoring scripts and individual run-level measurement files are not represented by this aggregated dataset.

## 8. Limitations

The dataset must be interpreted within the scope of the original academic lab evaluation.

Important limitations include:

- Measurements were obtained in virtual machines on an Apple M4 ARM64 host.
- Only the specified Windows and Ubuntu configurations were evaluated.
- Each scenario was repeated five times.
- The generated workloads do not represent every possible production workload.
- Windows and Linux memory metrics are not strictly equivalent.
- The dataset does not contain individual measurements from each run.
- The results do not establish a universal ranking of log collectors.
- Detection effectiveness and security-alert accuracy were outside the scope of the measurements.

For further details, see:

- `docs/methodology.md`
- `docs/performance-results.md`
- `docs/comparison-matrix.md`
- `docs/limitations-and-future-work.md`

## 9. Reuse and Reproducibility

These aggregated results may be used to understand and reproduce the comparisons presented in this repository, provided their academic lab context and measurement limitations are retained.

Do not derive or invent individual run-level measurements from the aggregate values.

For an independent recalculation or more detailed statistical analysis, the original measurement files and scripts would be required.

## 10. Disclaimer

The results document an academic evaluation conducted in a lab environment in the context of a Bachelor thesis with CBER Sàrl-S.

They are not production performance guarantees, certification results, or evidence of security detection effectiveness.
