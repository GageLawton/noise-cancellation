# Tested on Windows 11 Pro 25H2 (10.0.26200.9974) with CMake 4.4.4.
# Build and run the host tests in one step (Windows PowerShell). Works
# from any folder. Stops at the first command that fails. Any arguments
# go to ctest, e.g. `.\scripts\test.ps1 -R goertzel`.

$ErrorActionPreference = "Stop"

Set-Location (Join-Path $PSScriptRoot "..\test")

cmake -B build -S . -G "MinGW Makefiles"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

cmake --build build --parallel
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# Prefer the configured compiler's runtime DLLs over other toolchains on PATH.
$compiler = Select-String -Path build/CMakeCache.txt -Pattern '^CMAKE_CXX_COMPILER:[^=]+=(.+)$'
$compilerDir = Split-Path -Parent $compiler.Matches[0].Groups[1].Value
$oldPath = $env:PATH
try {
    $env:PATH = "$compilerDir;$oldPath"
    ctest --test-dir build --output-on-failure @args
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally {
    $env:PATH = $oldPath
}
