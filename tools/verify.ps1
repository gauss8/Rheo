#Requires -Version 7.0
<#
.SYNOPSIS
The one check for a change: the SDK, a locked restore, a non-incremental build at 0 warnings, the tests.
It runs the same on a PC and in CI (.github/workflows/ci.yml), and main takes a merge only when it passed.

.DESCRIPTION
A step that fails stops the script and its exit code becomes the script's. Nothing is piped, so a failure
cannot hide behind a filter.

The restore is its own step, in locked mode: a version Directory.Packages.props names that a
packages.lock.json does not is NU1004, a failure. A package bump restores once without --locked-mode to rewrite
the locks. --force makes the restore read the locks every time: without it a PC's obj\ can answer "up to date"
for a lock CI's fresh clone would refuse. A NuGet audit warning (NU1901 to NU1904, a vulnerable package) prints during the restore and fails
nothing; the build takes --no-restore because -warnaserror over an implicit restore would turn that advisory
into an error, and a new advisory never blocks an unrelated pull request.

An incremental build skips the compile and its analyzers with it, so the build is always --no-incremental, and
-warnaserror makes any warning fail it: "0 warnings" is the script's verdict, not a reader's.

The build and the tests are Debug, so a Debug.Assert guard fires in a test run.

    pwsh tools/verify.ps1
#>

$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

function Step([string]$name, [scriptblock]$run) {
    Write-Host "== $name"
    & $run
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAILED: $name (exit $LASTEXITCODE)"
        exit $LASTEXITCODE
    }
}

if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
    Write-Host "FAILED: the .NET SDK is not on the PATH"
    exit 1
}

# dotnet --version exits non-zero when no installed SDK is the one global.json pins
Step "SDK" { dotnet --version }
Step "restore" { dotnet restore Rheo.slnx --locked-mode --force }
Step "build" { dotnet build Rheo.slnx --configuration Debug --no-restore --no-incremental -warnaserror }
Step "test" { dotnet test --solution Rheo.slnx --configuration Debug --no-build }

Write-Host "== verify passed"
