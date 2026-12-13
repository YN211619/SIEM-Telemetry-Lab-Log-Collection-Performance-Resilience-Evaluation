# Collector Configuration Files

## 1. Purpose

This directory contains transcriptions of the collector configuration files shown in the original academic lab screenshots supplied for this repository.

The files document four configurations evaluated during the Bachelor thesis:

- Splunk Universal Forwarder on Windows
- NXLog Community Edition on Windows
- rsyslog on Ubuntu Linux
- systemd-journald collected through Splunk Universal Forwarder on Ubuntu Linux

The files are provided as technical reference material. They are not production deployment templates.

**Source and transcription note:** The files in this directory were transcribed from screenshots of the original configuration files. Whitespace was normalised for readability; configuration directives and values were retained as visible. The transcriptions have not been independently executed or syntax-validated. Where a screenshot does not show a complete configuration, this repository does not invent the missing content.

## 2. Directory Structure

```text
configs/
├── README.md
├── windows/
│   ├── splunk-universal-forwarder/
│   │   ├── inputs.conf
│   │   └── outputs.conf
│   └── nxlog/
│       └── nxlog.conf
└── linux/
    ├── rsyslog/
    │   ├── 30-clamav.conf
    │   ├── 40-suricata.conf
    │   └── 60-splunk.conf
    └── journald-splunk-uf/
        ├── inputs.conf
        └── outputs.conf
```

## 3. Configuration Overview

### Windows: Splunk Universal Forwarder

`windows/splunk-universal-forwarder/inputs.conf` defines the Windows Event Log inputs and Suricata EVE JSON file monitoring shown in the supplied screenshot.

`windows/splunk-universal-forwarder/outputs.conf` defines the Splunk TCP output group and the lab receiver `splunk-lab.local:9997`.

### Windows: NXLog Community Edition

`windows/nxlog/nxlog.conf` defines inputs for the Windows Security channel, the Windows Defender operational channel, and the Suricata EVE JSON file. It serialises events as JSON and forwards them to `splunk-lab.local` over TCP port `1514`.

### Linux: rsyslog

The following drop-in files are included:

| File | Purpose shown in the configuration |
|---|---|
| `30-clamav.conf` | Routes `local6` messages to a local ClamAV log file and to the lab Splunk receiver. |
| `40-suricata.conf` | Routes `local5` messages to a local Suricata log file and to the lab Splunk receiver. |
| `60-splunk.conf` | Defines a custom Syslog template and forwards authentication messages to the lab Splunk receiver. |

These are the three rsyslog files visible in the supplied screenshots. A complete system-wide rsyslog configuration is not included here.

### Linux: systemd-journald via Splunk Universal Forwarder

`linux/journald-splunk-uf/inputs.conf` contains the journal inputs for security-related events, ClamAV, and Suricata. It also shows the disabled `/var/log/auth.log` monitor input.

The screenshot identifies this file as:

`/opt/splunkforwarder/etc/apps/Splunk_TA_nix/local/inputs.conf`

`linux/journald-splunk-uf/outputs.conf` defines forwarding to `splunk-lab.local:9997`. The screenshot identifies this file as:

`/opt/splunkforwarder/etc/system/local/outputs.conf`

## 4. Lab-Specific Values

The configurations contain values from the academic lab, including:

- Receiver hostname: `splunk-lab.local`
- Windows host label: `win_pc1`
- Linux host label: `lin_pc1`
- Splunk Universal Forwarder receiving port: `9997`
- NXLog TCP output port: `1514`
- rsyslog TCP forwarding port: `514`

These values describe the thesis lab and may need to be changed before reuse elsewhere. The host labels and receiver name should not be mistaken for production infrastructure.

## 5. Review Before Reuse

Before deploying any file in another environment:

1. Verify the installed collector and add-on versions.
2. Review receiver hostnames, ports, indexes, sourcetypes, and host metadata.
3. Confirm that referenced Windows channels, Linux services, facilities, and log paths exist.
4. Review collection filters and disabled inputs.
5. Test the configuration in a non-production environment and confirm that events arrive as expected.

The files have been transcribed from screenshots and are not represented as independently tested deployment packages.

## 6. Security and Publication Notes

The supplied screenshots contain academic lab configuration values. Before adding further configuration files or logs, check for:

- Passwords, tokens, API keys, or other credentials
- Private keys or confidential certificates
- Customer information or identifiable customer logs
- Non-public corporate network information
- Other secrets or sensitive operational data

Do not publish secrets. If a value must be changed for publication, document that change so readers can distinguish the published version from the original lab configuration.

## 7. Scope and Transparency

These configurations document the collector setup used in an academic lab in the context of the Bachelor thesis project with CBER Sàrl-S.

They do not constitute a production deployment guide, and their inclusion does not imply that every possible configuration file or dependency from the original lab is present in this directory.

For the evaluation method, measured results, and limitations, see:

- `docs/lab-architecture.md`
- `docs/collector-configurations.md`
- `docs/methodology.md`
- `docs/limitations-and-future-work.md`
