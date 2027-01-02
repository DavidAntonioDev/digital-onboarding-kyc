# Loads the variables of .env into the current PowerShell session.
# Usage: .\load-env.ps1
param(
    [string]$Path = (Join-Path $PSScriptRoot '.env')
)

$ErrorActionPreference = 'Stop'

foreach ($line in Get-Content -LiteralPath $Path -Encoding UTF8) {
    $line = $line.Trim()
    if ($line -eq '' -or $line.StartsWith('#')) { continue }

    # Only the first "=" separates the name from the value.
    $name, $value = $line -split '=', 2
    if ($null -eq $value) {
        Write-Warning 'Skipped a line without "=".'
        continue
    }

    $name = $name.Trim()
    $value = $value.Trim()
    if ($value.Length -ge 2 -and $value.StartsWith('"') -and $value.EndsWith('"')) {
        $value = $value.Substring(1, $value.Length - 2)
    }

    [Environment]::SetEnvironmentVariable($name, $value, 'Process')
    Write-Host "Loaded $name"
}
