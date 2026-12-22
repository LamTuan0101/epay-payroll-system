#requires -Version 7.0
param([string]$Source = (Split-Path $PSScriptRoot -Parent))
$ErrorActionPreference = 'Stop'
Push-Location -LiteralPath $Source
try {
    if (!(Test-Path EPay.sln) -or !(Test-Path tests/EPay.Tests/EPay.Tests.csproj)) {
        throw 'Missing EPay source. Use -Source with the folder containing EPay.sln.'
    }
    dotnet sln EPay.sln list
    if ($LASTEXITCODE) { throw 'Solution check failed' }
    dotnet build EPay.sln -c Release
    if ($LASTEXITCODE) { throw 'Build failed' }
    dotnet run --project tests/EPay.Tests/EPay.Tests.csproj -c Release --no-build
    if ($LASTEXITCODE) { throw 'Test runner failed' }
} finally { Pop-Location }
