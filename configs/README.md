# Collector Configuration Files

## 1. Purpose

This directory contains the configuration files used for the log-collection setups evaluated during the Bachelor thesis project.

The purpose is to make the technical implementation more transparent and allow readers to inspect how the tested collectors were configured.

The files published here should correspond to the original academic lab configurations, except for explicitly documented changes required to remove sensitive information.

## 2. Directory Structure

```text
configs/
├── README.md
├── windows/
│   ├── splunk-universal-forwarder/
│   └── nxlog/
└── linux/
    ├── rsyslog/
    └── journald-splunk-uf/
```

### Windows

| Directory | Configuration |
|---|---|
| `windows/splunk-universal-forwarder/` | Splunk Universal Forwarder configuration for Windows 11 Pro ARM64. |
| `windows/nxlog/` | NXLog Community Edition configuration for Windows 11 Pro ARM64. |

### Linux

| Directory | Configuration |
|---|---|
| `linux/rsyslog/` | rsyslog configuration for Ubuntu 24.04 LTS ARM64. |
| `linux/journald-splunk-uf/` | Splunk Universal Forwarder and relevant NIX configuration used to collect systemd journal events. |

## 3. Evaluated Configurations

The thesis evaluated four log-collection configurations:

1. **Splunk Universal Forwarder on Windows**  
   Collects Windows Security Event Log events, Windows Defender operational events, and Suricata EVE JSON logs.

2. **NXLog Community Edition on Windows**  
   Uses Windows Event Log collection and file monitoring, with JSON transformation for selected event sources.

3. **rsyslog on Linux**  
   Collects system authentication messages, ClamAV messages, and Suricata events using facility-based routing and a custom Syslog template.

4. **systemd-journald via Splunk Universal Forwarder on Linux**  
   Collects journal data through the Splunk NIX add-on and forwards selected events to the Splunk receiver.

The configurations were tested in an academic virtual lab. They should not be interpreted as production deployment templates.

## 4. Configuration Dependencies

The configuration files may depend on:

- The operating-system version and architecture.
- The installed collector version.
- Required add-ons or modules.
- Local file paths and service names.
- The network configuration of the academic lab.
- The central Splunk receiver configuration.

Check these dependencies before reusing any configuration in another environment.

## 5. Security and Sanitisation

Before publishing configuration files, verify that they do not contain:

- Passwords or authentication tokens.
- Private keys or confidential certificates.
- Customer information or identifiable customer logs.
- Non-public corporate network information.
- Internal credentials or other secrets.

Academic lab identifiers may be retained where they belong to the isolated test environment and do not expose confidential production information.

Any change made for publication, including redaction or replacement of a sensitive value, should be documented clearly.

## 6. Reuse and Adaptation

These files are intended as technical references for understanding the thesis implementation.

They may require adaptation before use in another environment.

In particular, review receiver addresses, ports, file paths, service names, input selections, and output settings before deploying a configuration.

Do not assume that a configuration is production-ready simply because it worked in the academic lab.

## 7. Scope and Transparency

Only original configuration files that can be verified against the implementation described in the thesis have been presented as original test artefacts.

If a configuration has been modified since the thesis was completed, this modification will be documented and distinguished from the original test configuration.

No reconstructed or provisional configurations should be presented as files used during the experiments.
