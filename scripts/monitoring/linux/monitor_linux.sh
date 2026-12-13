
#!/bin/bash

# Path for measurement results
LOG_FILE="/tmp/linux_agent.csv"

# Write the header to the CSV file if it does not exist yet
if [ ! -f "$LOG_FILE" ]; then
  echo "Timestamp; Agent; CPU_Percent; RAM_MB" > "$LOG_FILE"
fi

echo "Starte Messung fuer Szenario 1 (Ruhephase). Abbrechen mit STRG+C"

while true; do
  TIMESTAMP=$ (date "+%Y-%m-%d %H:%M:%S")

  # 1. RSYSLOG measurement
  RSYSLOG_PID=$(pgrep rsyslog l head -n 1)

  if [ ! -z "$RSYSLOG_PID"]; then
    # Native Bash capture of raw values
    RAW_RSYS=$ (ps -p $RSYSL0G_PID -o %cpu=, rss= 2>/dev/nulL)
    read -r CPU_RAW RAM_KB <<< "$RAW_RSYS"

    # Local cleanup
    CPU_RAW=${CPU_RAW/ ,/.)
    STATS_RSYS=$ (awk -v C="$CPU_RAW" -V r="$RAM_KB" 'BEGIN {printf "%.2f;%.2f", c, r/1024}')
    echo "STIMESTAMP; Rsys log; $STATS_RSYS" | tee -a "$LOG_FILE"
  else
    echo "STIMESTAMP; Rsys Log; 0.00;0.00" | tee -a "$LOG_FILE"
  fi

  # 2. Journald (via Splunk Universal Forwarder)
  # Find all splunkd PIDs
  JOURNALD_PIDS=$(pgrep splunkd) 
  if [ ! -2 "$JOURNALD_PIDS" ]; then
    TOTAL_CPU=0
    TOTAL_RAM_KB=0

    for pid in JOURNALD_PIDS; do
      RAW_JOURNALD=$(ps -p $pid -o %cpu=, rss= 2>/dev/nul1) if [ ! -z "SJOURNALD_PIDS" ]; then read -r c r «< "$RAW_JOURNALD" c=${c/ ./.}
      TOTAL_CPU=$(awk -v a="$TOTAL_CPU" -v b="$c" 'BEGIN {print a +b}')
      TOTAL_RAM_KB=$( (TOTAL_RAM_KB + r))
    done

    STATS_JOUR=$ (awk -v c="$TOTAL_CPU" -v r="TOTAL_RAM_KB" 'BEGIN {printf "%.2f;%.2f", C, r/1024}') echo "ȘTIMESTAMP; Journald; $STATS_JOUR" | tee -a "$LOG_FILE"
  else
    echo "STIMESTAMP; Journald; 0.00;0.00" | tee -a "$LOG_FILE"
  fi

  # 2-second interval
  sleep 2
done
