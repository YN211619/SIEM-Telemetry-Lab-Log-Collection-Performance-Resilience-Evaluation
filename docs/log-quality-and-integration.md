# Log Quality and SIEM Integration

## Purpose and scope

This document records the log-format, parsing, normalization, and SIEM-integration observations made during the Bachelor thesis laboratory evaluation. It describes the four collector configurations on the platforms on which they were tested. The findings refer to the configured test environment and workloads; they should not be read as universal guarantees for every product version or deployment.

The practical evaluation focused on whether the configured collectors preserved useful event structure and metadata while transporting logs to Splunk Enterprise. It did **not** evaluate the detection effectiveness of Windows Defender, ClamAV, or Suricata.

## Tested collection paths

| Test configuration | Platform | Collection and forwarding path | SIEM input |
|---|---|---|---|
| Splunk Universal Forwarder (UF) | Windows 11 Pro ARM64 | Windows Event Log rendered as XML; Suricata EVE JSON read from file | Splunk-to-Splunk (S2S), TCP `9997` |
| NXLog Community Edition | Windows 11 Pro ARM64 | Windows Event Log transformed to JSON; Suricata EVE JSON read from file | TCP, port `1514` |
| rsyslog | Ubuntu 24.04 LTS ARM64 | System authentication logs and security-tool messages forwarded as Syslog text | TCP Syslog, port `514` |
| systemd-journald read by Splunk UF | Ubuntu 24.04 LTS ARM64 | Splunk UF reads journal records through the journald interface and forwards them | Splunk-to-Splunk (S2S), TCP `9997` |

These were alternative configurations tested sequentially or on isolated clones, not four agents operating concurrently on one endpoint.

## Format, parsing, and field extraction

### Windows: Splunk Universal Forwarder

The Windows Security Event Log was collected with `renderXml = true`. The thesis reports that the resulting hierarchical XML retained named event fields, such as `EventID` and `TargetUserName`, and could be parsed by Splunk without manually authored regular expressions in the evaluated setup.

The thesis characterizes this native XML path as offering direct compatibility with the Splunk Common Information Model (CIM) in the tested environment. This is a result of the evaluated input and SIEM configuration, not a claim that every Windows XML event is automatically CIM-normalized in every Splunk deployment.

The Windows Defender operational channel was collected as a separate input. Suricata's structured `eve.json` file was monitored as a JSON source.

### Windows: NXLog Community Edition

NXLog used its `im_msvistalog` input for the Windows Security Event Log and the `xm_json` module to serialize the events into structured JSON. The thesis reports that Splunk could extract fields from this JSON when the receiving input was configured with the appropriate JSON source type.

Compared with the UF XML path, the NXLog events also contained collector-specific metadata, including fields such as `Collection`, `SourceModuleName`, `SourceModuleType`, and `SeverityValue`. The thesis identifies these tags as useful for distinguishing the local collection path in the SIEM. It also notes that an explicit source-type assignment was needed for the intended CIM mapping in the evaluated Splunk environment.

Suricata's `eve.json` file was monitored with NXLog's `im_file` input. The `SavePos TRUE` setting retained the file read position.

### Linux: rsyslog

The rsyslog configuration forwarded Linux authentication and authorization messages and selected ClamAV and Suricata facilities. The data was sent as Syslog text using a custom `SplunkTemplate`.

In the thesis evaluation, Splunk extracted basic Syslog metadata, while the message payload itself remained largely unstructured in `_raw`. Additional parsing was therefore needed to expose values such as facility and severity as separate fields. The thesis describes this as a higher downstream parsing and normalization effort than with the structured XML, JSON, and journald paths.

The tested Syslog path was line-oriented. Multi-line JSON and firewall-style test blocks were split at line breaks rather than preserved as one structured event. UTF-8 text, including the German umlaut test characters, was transferred successfully in the tested environment.

### Linux: systemd-journald via Splunk UF

For this configuration, the Splunk Universal Forwarder read the binary journal records through the journald interface rather than reading the line-based `/var/log/auth.log` file. The thesis reports that journal metadata was available as separate fields, including `_SYSTEMD_UNIT`, `_PID`, and `SYSLOG_FACILITY`.

The tested configuration applied source-side filters using journald parameters and service/facility metadata. For example, ClamAV messages were selected by the `clamav-daemon.service` unit, and the Suricata stream was selected using `SYSLOG_FACILITY=21` (the configured `local5` facility).

The thesis reports that multi-line JSON payloads remained structurally intact because journald stored the payload as a journal field, and that the UTF-8 test characters were preserved. In the evaluated Splunk setup, the structured journal metadata reduced the need for custom regular-expression parsing compared with the rsyslog text path.

## Observed data-quality behavior under the test workload

| Test aspect | Splunk UF on Windows | NXLog CE on Windows | rsyslog on Linux | journald + UF on Linux |
|---|---|---|---|---|
| Event structure in the tested path | Hierarchical XML for Windows events | Structured JSON for Windows events | Syslog text with a custom header/template | Structured journal key-value metadata |
| Field extraction in the evaluated Splunk setup | Automatic parsing of the tested XML fields | JSON field extraction when the input type is configured accordingly | Basic metadata by default; additional parsing required for payload fields | Journal metadata exposed as fields |
| Multi-line test block | Preserved as one event using the configured boundaries | Split into five events with the tested line-based input behavior | Split at line boundaries in the tested Syslog path | Multi-line payload structure preserved |
| Encoding test | UTF-16 LE input handled and converted for the tested path | UTF-16 input required explicit `xm_charconv` handling; otherwise umlaut characters were corrupted | UTF-8 test input handled successfully | UTF-8 test input handled successfully |
| Source-side filtering / transformation | More limited in the evaluated approach; most processing remained downstream | Flexible filtering and transformation through NXLog execution rules | Flexible filtering and message formatting through RainerScript | Filtering available through the Splunk NIX add-on and journald parameters |

These entries summarize the specific test cases described in the thesis. They do not represent an exhaustive compatibility matrix for all possible event sources, encodings, or message formats.

## SIEM transport and endpoint visibility

The two Splunk Universal Forwarder configurations used S2S on TCP port `9997`. The thesis reports recurring keep-alive and metadata exchanges for these UF paths. In the evaluated architecture, these exchanges provided a signal that the endpoint-to-SIEM connection was still active and could help distinguish a silent agent or endpoint from a healthy, idle collection path.

NXLog and rsyslog used TCP connections on ports `1514` and `514`, respectively. The thesis notes that these paths did not send the same continuous administrative keep-alive metadata while idle. Consequently, the tested SIEM-side visibility of agent availability depended more on connection timeout behavior than it did with the UF paths.

This comparison concerns the transport and monitoring behavior observed in the lab. It is not a general statement that NXLog or rsyslog cannot be monitored; external health checks or management mechanisms were outside this specific comparison.

## Practical interpretation

The thesis findings show a trade-off between structured data and source-side processing flexibility:

- **Splunk UF on Windows** preserved native Windows event structure as XML and required little custom parsing in the evaluated Splunk setup. The evaluated configuration offered fewer source-side transformation options than NXLog.
- **NXLog CE on Windows** produced structured JSON and exposed useful collector metadata. It provided stronger source-side filtering and transformation options, but the test highlighted the need to configure the receiving source type, handle UTF-16 conversion explicitly, and address multi-line behavior for line-based file inputs.
- **rsyslog on Linux** used little additional structure beyond the Syslog text format in this setup. Its RainerScript rules allowed source-side filtering and formatting, but useful payload fields required more downstream parsing, and the line-oriented path did not preserve the multi-line test blocks.
- **journald via Splunk UF on Linux** exposed systemd journal metadata directly and preserved the multi-line test payload. It combined that structured local data source with the Splunk UF transport and filtering path.

The thesis therefore regarded the XML and journald paths as requiring less parsing effort in the tested Splunk environment, while the NXLog JSON path offered a useful balance of structure and source-side control. The rsyslog path remained useful for straightforward Syslog collection, but needed more downstream work to normalize the message payload.

## Limitations

- The observations are tied to the tested software versions, configurations, endpoint platforms, and synthetic laboratory workloads.
- The evaluation did not measure whether the security products detected real attacks or whether the resulting logs were sufficient for every incident-response use case.
- The thesis's statements about CIM compatibility describe the evaluated Splunk mappings and inputs. A deployment-specific review of sourcetypes, field aliases, and CIM mappings would still be necessary before operational use.
- The repository snapshot initially supplied for this portfolio contained the README only. The original collector configuration files, raw event samples, and test CSV files were not included in that snapshot. This document is therefore descriptive documentation of the thesis work, not a standalone reproduction package.

## Source

This document is based on the Bachelor thesis, *Systemüberwachung mit Agenten und SIEM: vergleichende Analyse und Evaluation marktgängiger Log-Agenten innerhalb einer SIEM-Architektur*, particularly the implementation and evaluation sections on Windows/Linux collector configuration and the qualitative analysis of log format, parsing, normalization, and SIEM integration.
