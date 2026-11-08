param([string]$ScilabExe)
$ErrorActionPreference='Stop'
if(-not $ScilabExe) {
    $installed=Get-Command 'WScilex-cli.exe' -ErrorAction SilentlyContinue
    if($installed) { $ScilabExe=$installed.Source }
    else {
        $registryPaths=@('HKLM:/Software/Microsoft/Windows/CurrentVersion/Uninstall/*',
          'HKLM:/Software/WOW6432Node/Microsoft/Windows/CurrentVersion/Uninstall/*',
          'HKCU:/Software/Microsoft/Windows/CurrentVersion/Uninstall/*')
        $scilabEntry=Get-ItemProperty $registryPaths -ErrorAction SilentlyContinue |
          Where-Object { $_.DisplayName -match '^scilab-' -and $_.InstallLocation } |
          Sort-Object DisplayName -Descending | Select-Object -First 1
        if($scilabEntry) { $ScilabExe=Join-Path $scilabEntry.InstallLocation 'bin/WScilex-cli.exe' }
    }
}
if(-not $ScilabExe -or -not (Test-Path -LiteralPath $ScilabExe)) {
    throw 'Scilab CLI not found. Pass -ScilabExe with the executable path.'
}
$savedPreference=$ErrorActionPreference
try {
    # Windows PowerShell treats any native stderr as an ErrorRecord.
    # Preserve the benign Tcl encoding message as text; trust exit + checks.
    $ErrorActionPreference='Continue'
    & $ScilabExe -nb -f (Join-Path $PSScriptRoot 'run_all.sce') -quit 2>&1 |
      ForEach-Object { $_.ToString() }
    $scilabExit=$LASTEXITCODE
} finally { $ErrorActionPreference=$savedPreference }
if($scilabExit -ne 0) { throw "Scilab failed: exit $scilabExit" }
if(-not (Test-Path -LiteralPath (Join-Path $PSScriptRoot 'output/SUCCESS.txt'))) {
    throw 'Scilab did not produce a success marker. Read output/run_log.txt.'
}
Write-Host 'All Lab 4 outputs and checks completed.'
