
#!/bin/bash
# Target path for the simulated Suricata multi-line JSON log
SURICATA_LOG="/tmp/suricata_stress_eve.json"

echo -e "\e[31m=== STARTE LINUX MAXIMAL-LAST (STRG+C zum Beenden) ===\e[0m"

while true; do
    # 1. LOG CHANNELS VIA LOGGER (local5, local6, auth)
    logger -p local6.info "ClamAV-Daemon: Scan-Event. Datei parsed: /tmp/payload_$(uuidgen).bin - STATUS: CLEAN"
    logger -p local5.warn "Suricata-IDS: Simulated Exploitation Attempt from 192.168.64.100"
    logger -p auth.notice "sshd[$(shuf -i 1000-9999 -n 1)]: Invalid user admin from 192.168.64.50"

    # 2. COMPLEX LOG FORMATS & MULTI-LINE STRUCTURES (JSON injection into file)
    cat << 'EOF' >> "$SURICATA_LOG"
{
  "timestamp": "2026-06-30T12:00:00.123456",
  "event_type": "alert",
  "multi_line_payload": {
     "header": "BEGIN_MALICIOUS_REQUEST",
     "content": "POST /wp-login.php HTTP/1.1\r\nHost: victim.local\r\nUser-Agent: AttackBot",
     "footer": "END_MALICIOUS_REQUEST"
  },
  "encoding_test": "Umlaute_äöü_ARM64_Evaluation"
}
EOF
done
