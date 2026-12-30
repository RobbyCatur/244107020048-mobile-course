param(
    [string]$FlutterBin = 'D:/new/flutter/bin',
    [string]$SocketTemp = 'D:/new'
)
$ErrorActionPreference = 'Stop'
$taskOldJavaOptions = $env:JAVA_TOOL_OPTIONS
$taskOldGradleOptions = $env:GRADLE_OPTS
if (-not (Test-Path -LiteralPath $SocketTemp -PathType Container)) {
    throw 'SocketTemp must point to an existing writable directory.'
}
$env:JAVA_TOOL_OPTIONS = ($taskOldJavaOptions + ' -Djdk.net.unixdomain.tmpdir="' + $SocketTemp + '"').Trim()
$env:GRADLE_OPTS = ($taskOldGradleOptions + ' -Dorg.gradle.workers.max=2 -Dorg.gradle.project.kotlin.incremental=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process').Trim()
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    & (Join-Path $FlutterBin 'flutter.bat') pub get
    if ($LASTEXITCODE -ne 0) { throw 'pub get gagal' }
    & (Join-Path $FlutterBin 'dart.bat') format --output=none --set-exit-if-changed lib test integration_test
    if ($LASTEXITCODE -ne 0) { throw 'Format belum rapi' }
    & (Join-Path $FlutterBin 'flutter.bat') analyze --fatal-infos
    if ($LASTEXITCODE -ne 0) { throw 'Analisis gagal' }
    & (Join-Path $FlutterBin 'flutter.bat') test --coverage
    if ($LASTEXITCODE -ne 0) { throw 'Test gagal' }
    & (Join-Path $FlutterBin 'flutter.bat') build apk --release
    if ($LASTEXITCODE -ne 0) { throw 'Build APK gagal' }
    & (Join-Path $FlutterBin 'flutter.bat') build appbundle --release
    if ($LASTEXITCODE -ne 0) { throw 'Build AAB gagal' }
} finally {
    Pop-Location
    if ($null -eq $taskOldJavaOptions) { Remove-Item Env:JAVA_TOOL_OPTIONS -ErrorAction SilentlyContinue }
    else { $env:JAVA_TOOL_OPTIONS = $taskOldJavaOptions }
    if ($null -eq $taskOldGradleOptions) { Remove-Item Env:GRADLE_OPTS -ErrorAction SilentlyContinue }
    else { $env:GRADLE_OPTS = $taskOldGradleOptions }
}
