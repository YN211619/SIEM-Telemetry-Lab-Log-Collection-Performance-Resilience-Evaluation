# Linux Monitoring Algorithm

This flowchart describes the monitoring logic represented by `monitor_linux.sh`.

```mermaid
flowchart TD
    A([Start]) --> B[Set the CSV output path]
    B --> C{Does the CSV file already exist?}
    C -- No --> D[Create the CSV file and write the header]
    C -- Yes --> E[Display the monitoring start message]
    D --> E
    E --> F[Capture the current timestamp]
    F --> G[Look up the first matching rsyslog process ID]
    G --> H{Was an rsyslog process found?}
    H -- Yes --> I[Read CPU percentage and RSS with ps]
    I --> J[Parse the values and normalise the decimal separator]
    J --> K[Convert RSS from KB to MB]
    K --> L[Append the Rsyslog measurement to the CSV]
    H -- No --> M[Append zero CPU and memory values for Rsyslog]
    L --> N[Look up splunkd process IDs]
    M --> N
    N --> O{Were any splunkd processes found?}
    O -- Yes --> P[Initialise total CPU and total RSS]
    P --> Q[Select the next splunkd process ID]
    Q --> R[Read CPU percentage and RSS with ps]
    R --> S{Are process statistics available?}
    S -- Yes --> T[Parse values and normalise the CPU decimal separator]
    T --> U[Add CPU and RSS values to the running totals]
    S -- No --> V[Skip the unavailable process statistics]
    U --> W{Are there more process IDs?}
    V --> W
    W -- Yes --> Q
    W -- No --> X[Convert total RSS from KB to MB]
    X --> Y[Append the Journald via Splunk UF measurement to the CSV]
    O -- No --> Z[Append zero CPU and memory values for Journald]
    Y --> AA[Wait for 2 seconds]
    Z --> AA
    AA --> F
```

## Processing steps

1. The script sets the output file. It creates the CSV header only if the file does not already exist.
2. At each monitoring cycle, it records a timestamp and looks up an `rsyslog` process.
3. If an `rsyslog` process is found, it reads CPU percentage and resident set size (RSS) with `ps`, processes the values, converts RSS from KB to MB, and appends a CSV row. If no process is found, it appends zero values.
4. The script then looks up all `splunkd` process IDs. These processes represent the Splunk Universal Forwarder collection path used for the journald measurements.
5. If `splunkd` processes are found, the script reads the CPU and RSS values for each available process and adds them to running totals. It then converts the total RSS from KB to MB and appends a Journald measurement row.
6. If no `splunkd` process is found, it appends zero values for the Journald measurement.
7. The script waits for 2 seconds and repeats the monitoring cycle.

## Calculation notes

- **CPU:** the `ps` `%CPU` value is read for each matching process; for the `splunkd` collection path, the values are added together.
- **Memory:** RSS is read in KB and divided by 1,024 to express it in MB. For multiple `splunkd` processes, RSS values are summed before conversion.
- The 2-second value is the script's polling interval. It does not, by itself, make the `ps` `%CPU` value a measurement of CPU usage exclusively during the preceding 2 seconds.
