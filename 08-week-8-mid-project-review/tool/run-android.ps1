param(
    [string]$FlutterBin = 'D:/new/flutter/bin',
    [string]$Device = 'LBBQON7XK79XS8NJ',
    [string]$SocketTemp = 'D:/new',
    [string]$ProjectPath = (Join-Path $PSScriptRoot '../../07-week-7-clean-architecture/week7_clean_notes'),
    [switch]$Profile,
    [switch]$Resident
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $SocketTemp -PathType Container)) {
    throw 'SocketTemp must point to an existing writable directory with a short path.'
}
$taskProjectPath = (Resolve-Path -LiteralPath $ProjectPath).Path
if (-not (Test-Path -LiteralPath (Join-Path $taskProjectPath 'pubspec.yaml'))) {
    throw 'ProjectPath must point to a Flutter project containing pubspec.yaml.'
}
$taskOldJavaOptions = $env:JAVA_TOOL_OPTIONS
$taskOldGradleOptions = $env:GRADLE_OPTS
$taskOption = '-Djdk.net.unixdomain.tmpdir="' + $SocketTemp + '"'
$env:JAVA_TOOL_OPTIONS = ($taskOldJavaOptions + ' ' + $taskOption).Trim()
$env:GRADLE_OPTS = ($taskOldGradleOptions + ' -Dorg.gradle.workers.max=2 -Dorg.gradle.project.kotlin.incremental=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process').Trim()
Push-Location $taskProjectPath
try {
    $taskFlutterArgs = @('run', '-d', $Device)
    if ($Profile) { $taskFlutterArgs += '--profile' }
    if (-not $Resident) { $taskFlutterArgs += '--no-resident' }
    & (Join-Path $FlutterBin 'flutter.bat') @taskFlutterArgs
    if ($LASTEXITCODE -ne 0) { throw 'Android build or launch failed; inspect Flutter output.' }
}
finally {
    Pop-Location
    if ($null -eq $taskOldJavaOptions) {
        Remove-Item Env:JAVA_TOOL_OPTIONS -ErrorAction SilentlyContinue
    } else {
        $env:JAVA_TOOL_OPTIONS = $taskOldJavaOptions
    }
    if ($null -eq $taskOldGradleOptions) {
        Remove-Item Env:GRADLE_OPTS -ErrorAction SilentlyContinue
    } else {
        $env:GRADLE_OPTS = $taskOldGradleOptions
    }
}
