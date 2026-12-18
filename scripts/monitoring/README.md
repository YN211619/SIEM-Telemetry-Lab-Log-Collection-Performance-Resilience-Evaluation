# Resource Monitoring Scripts

## 1. Purpose

This directory documents the PowerShell and Bash scripts used to measure the resource consumption of the log-collection agents evaluated during the Bachelor thesis.

The scripts run independently of the monitored agents and collect CPU and memory measurements at a nominal two-second sampling interval.

Their purpose is to observe the resource consumption of each collector during the different test scenarios without relying on graphical monitoring tools or complex external analysis applications.

The collected measurements are continuously written to semicolon-separated CSV files.

## 2. Directory Structure

```text
scripts/
└── monitoring/
    ├── README.md
    ├── windows/
    │   ├── monitor_windows.ps1
    │   └── algorithm.md
    └── linux/
        ├── monitor_linux.sh
        └── algorithm.md
```

## 3. Monitoring Scripts

| Script | Platform | Monitored processes | Output file |
|---|---|---|---|
| `monitor_windows.ps1` | Windows 11 Pro | Splunk Universal Forwarder (`splunkd`) and NXLog (`nxlog`) | `windows_agent.csv` |
| `monitor_linux.sh` | Ubuntu 24.04 LTS | rsyslog (`rsyslogd`) and Splunk Universal Forwarder (`splunkd`) | `linux_agent.csv` |

Two different scripts are used because Windows and Linux expose process performance information through different operating-system interfaces.

## 4. Why These Scripts Were Developed

The thesis compares the resource consumption of different log-collection agents.

A consistent monitoring approach was therefore required to observe the CPU and memory consumption of the collectors during the test scenarios.

The scripts were designed with the following objectives:

- Monitor the processes associated with the tested collectors.
- Collect CPU and memory measurements periodically.
- Keep the monitoring overhead low.
- Store measurements in a structured format for subsequent analysis.
- Provide timestamped records that can be compared across test runs.

The scripts are measurement tools. They do not generate the test workload and do not evaluate the security detection capabilities of the monitored agents.

## 5. Windows Monitoring Method

The Windows script uses PowerShell and the `Get-CimInstance` cmdlet to query:

`Win32_PerfFormattedData_PerfProc_Process`

This performance class provides formatted process performance data through WMI.

The thesis uses this approach instead of repeatedly calling `Get-Process`, with the intention of keeping the monitoring overhead low.

### CPU measurement

The script filters process instances using the configured process name:

- `splunkd`
- `nxlog`

It sums the `PercentProcessorTime` values of the matching instances and divides the result by the number of logical processors:

$$
CPU_{\text{utilisation}} =
\frac{\sum \text{PercentProcessorTime}}
{\text{Number of logical processors}}
$$

### Memory measurement

The script reads the `PrivateBytes` property and sums the values of the matching process instances.

The result is converted from bytes to the unit represented by the CSV field:

$$
Memory = \frac{PrivateBytes}{1,048,576}
$$

The thesis labels the resulting field `RAM_MB`. Strictly speaking, division by 1,048,576 produces a value in mebibytes (MiB), although the original CSV field name is retained.

The resulting values are written to `windows_agent.csv`.

## 6. Linux Monitoring Method

The Linux script uses Bash and standard command-line utilities.

The main tools are:

- `pgrep` to identify process IDs (PIDs).
- `ps` to read process CPU utilisation and resident memory.
- Bash string substitution to normalise the decimal separator.
- GNU `awk` to format values and convert memory units.

### CPU measurement

The script identifies the processes associated with rsyslog and the Splunk Universal Forwarder.

It reads the CPU value reported by `ps` and replaces a decimal comma with a decimal point when necessary.

For the Splunk Universal Forwarder process group, the values of the identified `splunkd` processes are accumulated.

**Important interpretation note:** The `ps` `%CPU` field represents CPU time used divided by the elapsed lifetime of the process. It is not a direct measurement of CPU utilisation exclusively during the last two-second interval. The two-second setting describes the script's sampling cycle, not the time window used internally by `ps` to calculate `%CPU`.

### Memory measurement

The script reads the process Resident Set Size (RSS).

RSS is reported in kilobytes and converted to megabytes using:

$$
RAM_{MB} = \frac{RSS_{KB}}{1024}
$$

The aggregated and formatted measurements are written to `linux_agent.csv`.

## 7. Measurement Output

Both scripts use the following CSV column structure:

```text
Timestamp; Agent; CPU_Percent; RAM_MB
```

The columns represent:

| Column | Description |
|---|---|
| `Timestamp` | Date and time of the measurement. |
| `Agent` | Name of the monitored collector. |
| `CPU_Percent` | CPU utilisation reported or calculated by the script. |
| `RAM_MB` | Memory measurement converted to the CSV's MB-labelled unit. |

If a monitored process is not found, the scripts write a zero-valued record for that agent.

The Windows script creates or overwrites its output file header when it starts. The Linux script creates the file and writes its header only when the file does not already exist.

## 8. Measurement Interval

The scripts use a two-second sleep between measurement cycles.

The actual time between successive measurement timestamps can be slightly longer because the queries and calculations also take time to execute.

The scripts continue running until they are manually interrupted.

## 9. Algorithms

Each script has a separate flowchart explaining its control flow and measurement operations.

- [Windows monitoring algorithm](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/scripts/monitoring/windows)
- [Linux monitoring algorithm](https://github.com/YN211619/SIEM-Telemetry-Lab-Log-Collection-Performance-Resilience-Evaluation/tree/main/scripts/monitoring/linux)

These flowcharts describe the reconstructed implementations and the measurement logic documented in the thesis.

## 10. Important Metric Limitations

The Windows and Linux scripts do not measure memory in exactly the same way.

- Windows uses `PrivateBytes`.
- Linux uses Resident Set Size (RSS).

These two metrics represent different aspects of process memory consumption and should not be treated as equivalent.

There is also a CPU measurement difference: the Linux `ps` `%CPU` field is based on CPU time over the lifetime of the process. Consequently, the two-second sampling interval does not make the Linux CPU value an instantaneous two-second average.

Cross-platform comparisons must therefore be interpreted with these methodological limitations in mind.

## 11. Source and Reconstruction Status

The documentation is based on the Bachelor thesis section:

**“Funktionsweise der messtechnischen Erfassungsskripte”**

The PowerShell and Bash source excerpts supplied for this repository contained apparent transcription and formatting errors.

The code files in this directory are therefore reconstructed implementations based on the supplied excerpts and the thesis methodology. They are not verified byte-for-byte copies of the original figures.

Before describing them as exact original thesis artefacts, compare them with the complete source code shown in the original thesis figures or recover the original script files.

Any subsequent changes should be documented separately from the thesis implementation.

## 12. References

- Microsoft Learn, [Monitoring Performance Data](https://learn.microsoft.com/en-us/windows/win32/wmisdk/monitoring-performance-data)
- Microsoft Learn, [Win32_PerfRawData_PerfProc_Process — PrivateBytes](https://learn.microsoft.com/en-us/previous-versions/aa394323(v=vs.85))
- procps, [ps(1) — Linux manual page](https://man7.org/linux/man-pages/man1/procps.1.html)
