# Collector Configurations

## 1. Scope

This document describes the four log-collection configurations implemented and evaluated in the Bachelor thesis laboratory. It records the configuration approach and data sources documented in the thesis; it is not a deployment guide and does not claim to provide complete, ready-to-run configuration files.

The configurations were evaluated on their respective guest platforms:

| Guest platform | Evaluated configuration | Destination interface |
|---|---|---|
| Windows 11 Pro ARM64 (`win_pc1`) | Splunk Universal Forwarder | Splunk-to-Splunk, TCP `9997` |
| Windows 11 Pro ARM64 (`win_pc1`) | NXLog Community Edition | TCP port `1514` |
| Ubuntu 24.04 LTS ARM64 (`lin_pc1`) | rsyslog | Syslog over TCP, port `514` |
| Ubuntu 24.04 LTS ARM64 (`lin_pc1`) | systemd-journald read by Splunk Universal Forwarder | Splunk-to-Splunk, TCP `9997` |

These are four tested platform-specific configurations, not four products tested on one identical operating system. Collectors were tested sequentially or on isolated cloned systems to avoid interference from concurrent collector processes.

## 2. Windows: Splunk Universal Forwarder

**Platform:** Windows 11 Pro ARM64 (`win_pc1`)  
**Install directory:** `C:\Program Files\SplunkUniversalForwarder`  
**Destination:** `splunk-lab.local:9997` using the Splunk-to-Splunk protocol.

### Configuration layout

The configuration separates event input from network output:

- `inputs.conf` defines the Windows event channels and file monitoring inputs.
- `outputs.conf` defines forwarding to the central Splunk instance. The documented output group is `default-autolb-group`.

### Sources and handling

- **Windows Security Event Log:** The Security channel is collected. General Application, System and Print Service inputs were disabled for the experiment. The settings `start_from = oldest` and `current_only = 0` allow existing events to be read when the forwarder starts.
- **Checkpointing:** `checkpointInterval = 5` writes the current read position to disk every five seconds.
- **Event format:** `renderXml = true` requests the Windows event data in XML format.
- **Filtering:** Two blacklist rules filter selected event records, including Event ID `4662` subject to the Group Policy-related condition described in the thesis, and Event ID `566`.
- **Windows Defender:** The Defender operational channel is collected separately, tagged with `Collection::Splunk_Winevent_AV`, and sent to the `windows_av` index.
- **Suricata:** The `eve.json` file is monitored as a file input. Its JSON content is declared using the `_json` parser and sent to the main index.

## 3. Windows: NXLog Community Edition

**Platform:** Windows 11 Pro ARM64 (`win_pc1`)  
**Install directory:** `C:\Program Files\nxlog`  
**Destination:** TCP port `1514` on the central Splunk receiver.

### Configuration layout

The tested setup is controlled by one central configuration file, `nxlog.conf`. The thesis describes explicitly loaded modules for Syslog processing, character-set conversion and JSON formatting (`xm_json`). NXLog's own log file is configured for rotation at a size of 5 MB.

### Sources and handling

- **Windows Security Event Log:** The native `im_msvistalog` input reads the Security channel. The configuration applies a regular-expression-based formatting step, sets the collection metadata to `nxlog`, and sets the host name to `win_pc1`. The `to_json` function serializes the event as JSON.
- **Windows Defender:** The Defender operational channel is collected separately and tagged with `$Collection = nxlog_AV`.
- **Suricata:** The `im_file` input monitors `eve.json`. `SavePos TRUE` stores the file read position so that collection can resume from the recorded position after a service restart. The events are tagged `nxlog_IDS` and serialized as JSON.

The thesis describes the centralized `nxlog.conf` implementation and its file-position persistence. It does not include a complete, independently deployable copy of that configuration in the repository snapshot reviewed for this portfolio.

## 4. Linux: rsyslog

**Platform:** Ubuntu 24.04 LTS ARM64 (`lin_pc1`)  
**Configuration directory:** `/etc/rsyslog.d/`  
**Destination:** `splunk-lab.local`, Syslog over TCP, port `514`.

### Configuration layout

The setup uses three numerically ordered configuration files under `/etc/rsyslog.d/`:

| File | Purpose documented in the thesis |
|---|---|
| `30-clamav.conf` | Collects ClamAV messages from facility `local6` and writes a local copy to `/var/log/clamav_syslog.log`. |
| `40-suricata.conf` | Collects Suricata messages from facility `local5` and writes a local copy to `/var/log/suricata_syslog.log`. |
| `60-splunk.conf` | Defines forwarding to the SIEM and handles operating-system authentication and authorization messages. |

### Sources and handling

- **ClamAV:** `local6.*` captures all priorities from the `local6` facility. Messages are stored locally and forwarded.
- **Suricata:** The `local5` facility is captured and stored locally before forwarding.
- **System authentication and authorization:** The selector `auth,authpriv.*` collects these operating-system messages.
- **Forwarding format:** A custom template named `SplunkTemplate` sets the Syslog header host name to `lin_pc1` and adds the evaluation marker `[Collection=syslog]` to the payload.
- **Transport:** The thesis documents TCP forwarding using rsyslog's `@@` destination syntax to `splunk-lab.local` on port `514`.

## 5. Linux: systemd-journald read by Splunk Universal Forwarder

**Platform:** Ubuntu 24.04 LTS ARM64 (`lin_pc1`)  
**Forwarder install directory:** `/opt/splunkforwarder`  
**Input configuration directory:** `/opt/splunkforwarder/etc/apps/Splunk_TA_nix/local/`  
**Destination:** `splunk-lab.local:9997` using the Splunk-to-Splunk protocol.

### Configuration layout

This configuration uses systemd-journald as the local event source and Splunk Universal Forwarder as the reader and transport component. The Forwarder's `outputs.conf` uses the same destination approach as the Windows Forwarder setup and sends compressed data to port `9997`.

The relevant inputs are defined in the Splunk NIX add-on's `inputs.conf`. The line-based `/var/log/auth.log` input is explicitly disabled (`disabled = 1`) to avoid collecting the same authentication events through both the text file and the journal input.

### Sources and handling

- **System authentication and authorization:** The journal input filters Syslog facilities `4` (authentication) and `10` (authorization). The stream is assigned the host name `lin_pc1`, the sourcetype `linux_secure_journald`, and the collection tag `Collection::SplunkUF_Journald`.
- **ClamAV:** A dedicated journal input filters on `_SYSTEMD_UNIT=clamav-daemon.service`. The stream uses the `linux_journald_clamav` sourcetype and the `Collection::journald_clamav` tag.
- **Suricata:** A dedicated journal input filters on `SYSLOG_FACILITY=21`, the numeric facility corresponding to `local5` in this setup. The stream is sent to the main index with the host name `lin_pc1` and a collection tag identifying the Journald/Suricata input.

The key implementation distinction is that the Forwarder reads the journal data through the systemd journal interface rather than monitoring a text export of the journal.

## 6. Configuration comparison at a glance

| Configuration | Main local inputs | Source-side handling documented | Forwarding / output |
|---|---|---|---|
| Windows Splunk Universal Forwarder | Security Event Log, Defender operational channel, Suricata `eve.json` | XML event rendering, event filtering, file JSON parsing, checkpoint interval | Splunk-to-Splunk to `splunk-lab.local:9997` |
| Windows NXLog CE | Security Event Log, Defender operational channel, Suricata `eve.json` | Event transformation to JSON, metadata tagging, file-position persistence | TCP port `1514` |
| Linux rsyslog | `auth` / `authpriv`, ClamAV `local6`, Suricata `local5` | Facility-based routing, local copies, custom Syslog template | Syslog over TCP to `splunk-lab.local:514` |
| Linux Journald + Splunk UF | systemd journal: authentication, authorization, ClamAV, Suricata | Journal API inputs, facility and service filters, collection metadata | Splunk-to-Splunk to `splunk-lab.local:9997` |

## 7. Scope and interpretation notes

- The four entries above describe the configurations actually evaluated in the academic laboratory. They should not be interpreted as a universal product comparison across identical operating systems.
- The use of Windows Defender, ClamAV and Suricata in this setup provided log sources. The thesis evaluated collection and forwarding behaviour; it did not evaluate the detection effectiveness of those security products.
- The repository snapshot reviewed when this portfolio was prepared contained a README but not the original collector configuration files. This document therefore explains the implemented approach but does not claim that the full configurations are currently available for deployment from this repository.
- Exact configuration files, scripts or screenshots should only be added to the public repository after checking that they are the original laboratory artifacts and contain no credentials, secrets or unrelated private information.
- The configurations and identifiers in this document refer to the academic test environment, not to CBER Sàrl-S production infrastructure.

## Source basis

This document is based on the Bachelor thesis, especially the laboratory implementation and collector configuration sections, with operating and configuration context.
