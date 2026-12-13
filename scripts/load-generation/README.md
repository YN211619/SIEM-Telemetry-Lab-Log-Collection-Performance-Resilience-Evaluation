
# Load Generation Scripts

## 1. Purpose

This directory contains the load-generation scripts used in Scenario 2 of the Bachelor thesis project: **Load and Scalability Evaluation (Full-Load Injection)**.

The objective of this scenario is to evaluate the scalability, resource consumption, resource allocation, and structural stability of the evaluated log agents under continuous high-volume log generation.

The scripts generate different types of system events and log data through operating-system logging channels and files. This creates a sustained workload for the log collection agents and their processing pipelines.

## 2. Test Scenario

Scenario 2 consists of a continuous load-injection test with the following characteristics:

- **Duration:** 10 minutes per test run.
- **Repetitions:** 5 independent runs per evaluated agent.
- **Execution mode:** Continuous execution without an intentional delay between iterations.
- **Platforms:** Windows 11 Pro ARM64 and Ubuntu 24.04 LTS ARM64.
- **Monitoring:** CPU and memory consumption are recorded separately using the monitoring scripts.

The load generators run independently of the resource-monitoring scripts to reduce measurement overhead.

## 3. Directory Structure

```text
scripts/
└── load-generation/
    ├── README.md
    ├── start_load_windows.ps1
    └── start_load_linux.sh
```

## 4. Windows Load Generator

**Script:** `start_load_windows.ps1`

The Windows load generator creates system activity through several operating-system components.

### 4.1 Security Event Generation

The script repeatedly executes Windows commands such as `net user` and `net use`.

These operations generate account-management and authentication-related activity, including:

- Account creation and deletion.
- Account activation and deactivation.
- Password modification.
- Failed network authentication attempts.

The objective is to generate Windows Security events for collection and processing by the evaluated agents.

### 4.2 Registry Modifications

The script creates the registry path:

`HKCU:\Software\CBER_Load_Test`

It then creates or overwrites five registry properties with randomly generated values.

This produces repeated registry activity that can be relevant to Windows auditing and event collection.

### 4.3 PowerShell Script Block Logging

The script generates a random value and executes a dynamically constructed PowerShell command using `Invoke-Expression`.

This is intended to produce PowerShell Script Block Logging telemetry, particularly Event ID 4104, when the corresponding logging policy is enabled.

### 4.4 Multi-Line Log Generation and Encoding

The script appends structured multi-line records to:

`C:\Users\Public\windows_firewall_stress.log`

The generated content includes:

- A simulated firewall log entry.
- Explicit block delimiters: `[BLOCK_START]` and `[BLOCK_END]`.
- A simulated HTTP request.
- Special characters and German umlauts (`ÄÖÜß`).

The file is written using UTF-16 LE encoding through PowerShell's `Out-File -Encoding Unicode` option.

This part of the test evaluates file monitoring, multi-line handling, and character encoding.

### 4.5 Performance Counter Queries

The script queries Windows performance counters for:

- Total processor utilization.
- Available physical memory.

These queries are intended to generate additional performance-counter activity.

## 5. Linux Load Generator

**Script:** `start_load_linux.sh`

The Linux load generator produces continuous log traffic through two main mechanisms.

### 5.1 System Logging via `logger`

The script repeatedly sends messages through the Linux logging interface using `logger`.

The generated messages use the following facilities and priorities:

| Facility / Priority | Simulated source | Purpose |
|---|---|---|
| `local6.info` | ClamAV | Simulated antivirus scan events |
| `local5.warn` | Suricata IDS | Simulated intrusion detection alerts |
| `auth.notice` | SSH | Simulated failed authentication events |

Random values are included in generated file names and SSH process identifiers to introduce variation in the messages.

### 5.2 Multi-Line JSON File Generation

The script continuously appends JSON objects to:

`/tmp/suricata_stress_eve.json`

The generated records contain:

- A timestamp.
- An event type.
- A nested multi-line payload.
- A simulated HTTP request.
- Special characters and German umlauts (`äöü`).

This tests file monitoring, JSON handling, multi-line event processing, and character encoding.

Each JSON object is appended as a separate record. The resulting file is therefore a sequence of JSON objects rather than necessarily one single JSON document.

## 6. Relationship with Resource Monitoring

The load-generation scripts are used together with the monitoring scripts in:

`scripts/monitoring/`

| Platform | Load generator | Resource monitoring |
|---|---|---|
| Windows | `start_load_windows.ps1` | `monitor_windows.ps1` |
| Linux | `start_load_linux.sh` | `monitor_linux.sh` |

The monitoring scripts record CPU and memory consumption at two-second intervals.

The collected measurements are subsequently used for the performance evaluation documented in:

- `docs/methodology.md`
- `docs/performance-results.md`

## 7. Important Considerations

- Both load generators run continuously until manually interrupted.
- Neither script contains an internal ten-minute timer. The ten-minute duration is controlled by the test procedure.
- The scripts generate real system activity, not merely synthetic text output.
- The Windows script performs actual local account operations and registry modifications.
- The Windows script contains hardcoded test credentials and should only be executed in an isolated test environment.
- The Linux script continuously appends data to its JSON output file. The file can grow significantly during execution.
- The generated workload depends on operating-system configuration, logging policies, permissions, and the availability of the relevant services.

**These scripts are intended exclusively for controlled laboratory evaluation. They should not be executed on production systems.**
