param(
    [string]$FlutterBin = 'D:/new/flutter/bin',
    [string]$Device = 'LBBQON7XK79XS8NJ',
    [string]$SocketTemp = 'D:/new'
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $SocketTemp -PathType Container)) {
    throw 'SocketTemp must point to an existing writable directory with a short path.'
}
$taskOldJavaOptions = $env:JAVA_TOOL_OPTIONS
$taskOption = '-Djdk.net.unixdomain.tmpdir="' + $SocketTemp + '"'
$env:JAVA_TOOL_OPTIONS = ($taskOldJavaOptions + ' ' + $taskOption).Trim()
Push-Location (Join-Path $PSScriptRoot '../../07-week-7-clean-architecture/week7_clean_notes')
try {
    & (Join-Path $FlutterBin 'flutter.bat') run -d $Device --no-resident
    if ($LASTEXITCODE -ne 0) { throw 'Android build or launch failed; inspect Flutter output.' }
}
finally {
    Pop-Location
    if ($null -eq $taskOldJavaOptions) {
        Remove-Item Env:JAVA_TOOL_OPTIONS -ErrorAction SilentlyContinue
    } else {
        $env:JAVA_TOOL_OPTIONS = $taskOldJavaOptions
    }
}
