param([string]$FlutterBin = 'D:/new/flutter/bin')
$ErrorActionPreference = 'Stop'
$taskProject = Join-Path $PSScriptRoot '../../07-week-7-clean-architecture/week7_clean_notes'
Push-Location $taskProject
try {
    & (Join-Path $FlutterBin 'flutter.bat') pub get
    if ($LASTEXITCODE -ne 0) { throw 'pub get failed' }
    & (Join-Path $FlutterBin 'dart.bat') format --output=none --set-exit-if-changed lib test
    if ($LASTEXITCODE -ne 0) { throw 'format check failed' }
    & (Join-Path $FlutterBin 'flutter.bat') analyze --no-pub --fatal-infos
    if ($LASTEXITCODE -ne 0) { throw 'analyze failed' }
    & (Join-Path $FlutterBin 'flutter.bat') test --no-pub --coverage
    if ($LASTEXITCODE -ne 0) { throw 'tests failed' }
    python (Join-Path $PSScriptRoot 'check_architecture.py')
    if ($LASTEXITCODE -ne 0) { throw 'architecture scan failed' }
}
finally {
    Pop-Location
}
