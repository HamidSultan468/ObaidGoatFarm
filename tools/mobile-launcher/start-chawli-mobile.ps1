# Opens the Chawli Smart Farms Android app on the Chawli-Test emulator.
# Starts the emulator if it is not running, waits for boot, then launches the app.
# Uses only the Chawli-Test AVD. Does not start any backend or web server.

$ErrorActionPreference = 'Stop'
$sdk      = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$adb      = Join-Path $sdk 'platform-tools\adb.exe'
$emulator = Join-Path $sdk 'emulator\emulator.exe'
$avd      = 'Chawli-Test'
$package  = 'com.tangentsmartmanager.app'
$logFile  = Join-Path $env:TEMP 'chawli-mobile-launcher.log'

function Write-Log([string]$msg) {
    Add-Content -LiteralPath $logFile -Value ("{0}  {1}" -f (Get-Date -Format s), $msg)
}

function Show-Error([string]$msg) {
    Write-Log "ERROR: $msg"
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show($msg, 'Chawli Smart Farms Mobile', 'OK', 'Error') | Out-Null
    exit 1
}

if (-not (Test-Path $adb))      { Show-Error "adb not found: $adb" }
if (-not (Test-Path $emulator)) { Show-Error "Android emulator not found: $emulator" }

# Find a running emulator whose AVD name is Chawli-Test.
function Get-ChawliSerial {
    $lines = & $adb devices 2>$null | Select-String '^emulator-\d+\s+device'
    foreach ($line in $lines) {
        $serial = ($line.ToString() -split '\s+')[0]
        $name = (& $adb -s $serial emu avd name 2>$null | Select-Object -First 1)
        if ($name -and $name.Trim() -eq $avd) { return $serial }
    }
    return $null
}

& $adb start-server 2>$null | Out-Null
$serial = Get-ChawliSerial

if (-not $serial) {
    Write-Log "Starting emulator $avd"
    Start-Process -FilePath $emulator -ArgumentList @('-avd', $avd) -WindowStyle Normal
    $deadline = (Get-Date).AddMinutes(4)
    while (-not $serial -and (Get-Date) -lt $deadline) {
        Start-Sleep -Seconds 3
        $serial = Get-ChawliSerial
    }
    if (-not $serial) { Show-Error "Emulator $avd did not start within 4 minutes." }
}

# Wait for Android to finish booting.
$deadline = (Get-Date).AddMinutes(4)
do {
    $boot = (& $adb -s $serial shell getprop sys.boot_completed 2>$null | Out-String).Trim()
    if ($boot -eq '1') { break }
    Start-Sleep -Seconds 2
} while ((Get-Date) -lt $deadline)
if ($boot -ne '1') { Show-Error "Emulator $avd did not finish booting within 4 minutes." }

# Check that the app is installed.
$installed = & $adb -s $serial shell pm list packages $package 2>$null | Select-String "package:$package$"
if (-not $installed) {
    Show-Error "The app ($package) is not installed on $avd. Run 'flutter run' from the app folder once to install it."
}

Write-Log "Launching $package on $serial"
& $adb -s $serial shell monkey -p $package -c android.intent.category.LAUNCHER 1 2>$null | Out-Null
