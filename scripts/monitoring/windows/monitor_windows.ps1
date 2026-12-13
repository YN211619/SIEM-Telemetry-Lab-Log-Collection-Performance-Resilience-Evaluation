
# Path for measurement results

$LogPath = "C: \Users\Public\windows_agent.csv"

# Write the header to the CSV file

"Timestamp; Agent; CPU_Percent; RAM_MB" | Out-File -FilePath $LogPath -Encoding UTF8 -Force

Write-Host "Starting resource monitoring. Stop with CTRL+C." -ForegroundColor Green

while ($true) {

$Timestamp = (Get-Date) .ToString("yyyy-MM-dd HH: mm: ss")

# Define the processes to monitor

$Agents = @{

"Splunk_UF" = "splunkd"

"NXLog"= "nxlog"

foreach ($Key in $Agents.Keys) {

$ProcName = $Agents [$Key]

# Query process data via CIM/WMI

$ProcStats = Get-CimInstance Win32_PerfFormattedData_PerfProc_Process -Filter "Name LIKE '$ProcName%'" -ErrorAction SilentlyContinue

# Check whether the process is running

if ($ProcStats) {

# Sum all process instances

$CpuSum = (SProcStats | Measure-Object -Property PercentProcessorTime -Sum). Sum

# CPU usage

$CpuPercent = [Math]: :RoundSCpuSum / Senv:NUMBER_OF_PROCESSORS), 2)

# Retrieve RAM usage (Private Bytes / 1 MB)

$RamSum = (SProcStats | Measure-Object -Property PrivateBytes -Sum) .Sum

$RamMB = [Math] ::Round SRamSum /1MB), 2)

# Write data to the CSV file

"$Timestamp; $Key; $CpuPercent; SRamMB" | Out-File -FilePath $LogPath -Encoding UTF8 -Append

} else

# If the process is not running

"$Timestamp; $Key;0.00;0.00" | Out-File -FilePath $LogPath -Encoding UTF8 -Append

# 2-second interval as defined in the methodology

Start-Sleep -Seconds 2

Out-File -FilePath .\monitor_idle.ps1 -InputObject $Code -Encodeing UTF8 -Force

