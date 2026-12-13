
# Path for the simulated firewall/multi-line log with special encoding (UTF-16 LE)
$MultiLineLogPath = "C:\Users\Public\windows_firewall_stress.log"
$TestUser = "CBER_LoadBench"

Write-Host "=== STARTE REALE MAXIMAL-LAST (STRG+C zum Beenden) ===" -ForegroundColor Red

while ($true) {
    # 1. LOGGING LEVEL & CHANNELS: Security Event IDs (4624, 4625, 4720 etc.)
    net user $TestUser "LoadPass123!" /add /y 2>$null
    net user $TestUser /active:yes 2>$null
    net user $TestUser "NewLoadPass456!" 2>$null
    net user $TestUser /active:no 2>$null
    net user $TestUser /delete /y 2>$null
    net use X: \\127.0.0.1\C$ /user:FalscherUser "FalschesPasswort" 2>$null # Triggers 4625
    
    # 2. WINDOWS REGISTRY MODIFICATIONS
    $RegPath = "HKCU:\Software\CBER_Load_Test"
    if (-not (Test-Path $RegPath)) { New-Item $RegPath -Force | Out-Null }
    1..5 | ForEach-Object { New-ItemProperty -Path $RegPath -Name "StressKey_$_" -Value (Get-Random) -PropertyType String -Force | Out-Null }
    
    # 3. POWERSHELL LOG DATA (Triggers Script Block Logging Event ID 4104)
    $RandomValue = Get-Random
    Invoke-Expression -Command "Write-Output 'CBER_SIEM_STRESS_TEST_DATA_$RandomValue'" | Out-Null

    # 4. MULTI-LINE HANDLING & ENCODING (Complex structures in UTF-16)
    $MultiLinePayload = @"
2026-06-30 12:00:00 ALLOW TCP 192.168.64.100 192.168.64.5 443 51234 - - - - - - - - -
[BLOCK_START]
  Reason: "Simulated Advanced Threat Detection Pattern"
  Payload: "GET /malicious_payload.exe HTTP/1.1\r\nHost: evil.local"
  Encoding_Check: "ÄÖÜß @ ARM64_Architecture_Stress"
[BLOCK_END]
"@
    $MultiLinePayload | Out-File -FilePath $MultiLineLogPath -Encoding Unicode -Append

    # 5. PERFORMANCE COUNTER QUERIES (Triggers the agents' counter inputs)
    $null = Get-Counter -Counter "\Prozessor(_Total)\% Prozessorzeit", "\Arbeitsspeicher\Verfügbare MBytes" -ErrorAction SilentlyContinue
}
