# Windows Monitoring Algorithm

This flowchart describes the monitoring logic represented by `monitor_windows.ps1`.

```mermaid
flowchart TD
    A([Start]) --> B[Set the CSV output path]
    B --> C[Create the CSV file and write the header]
    C --> D[Display the monitoring start message]
    D --> E[Capture the current timestamp]
    E --> F[Define the monitored processes: Splunk UF and NXLog]
    F --> G[Select the next agent]
    G --> H[Query process data through CIM/WMI]
    H --> I{Matching process instances found?}
    I -- Yes --> J[Sum PercentProcessorTime for the matching instances]
    J --> K[Divide the CPU sum by the number of logical processors]
    K --> L[Sum PrivateBytes and convert the result to MB]
    L --> M[Append timestamp, agent, CPU and memory values to the CSV]
    I -- No --> N[Append timestamp, agent and zero CPU and memory values]
    M --> O{Are there more agents to process?}
    N --> O
    O -- Yes --> G
    O -- No --> P[Wait for 2 seconds]
    P --> E
```

## Processing steps

1. The script sets the output file and writes the CSV header when it starts.
2. At each monitoring cycle, it records a timestamp and iterates over the configured agent process names (`splunkd` and `nxlog`).
3. For each agent, it queries `Win32_PerfFormattedData_PerfProc_Process` through `Get-CimInstance`.
4. When matching process instances are found, it sums `PercentProcessorTime`, normalises the sum by the number of logical processors, and converts the sum of `PrivateBytes` from bytes to MB.
5. It appends one CSV row for the agent. If no matching process is found, it writes zero values for CPU and memory.
6. The script waits for 2 seconds and repeats the monitoring cycle.

## Calculation notes

- **CPU:** sum of `PercentProcessorTime` divided by the number of logical processors.
- **Memory:** sum of `PrivateBytes` divided by 1,048,576 to express the value in MB.

> **Source fidelity note:** This flowchart documents the apparent monitoring logic in the supplied script. The pasted PowerShell source contains transcription or formatting artefacts, so the flowchart should not be taken as proof that the pasted code is directly executable. The final `Out-File` line in the supplied text is not shown as part of the monitoring cycle because it appears separate from the measurement logic.
