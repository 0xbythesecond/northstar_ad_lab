<#
.SYNOPSIS
    Captures domain controller health output into timestamped files for lab documentation.
.DESCRIPTION
    Runs dcdiag, repadmin and FSMO queries and writes each to logs\<timestamp>_<host>_<check>.txt.
    Run from an elevated PowerShell prompt on the DC.
#>
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path $PSScriptRoot '..\logs')
)

$ErrorActionPreference = 'Continue'
$stamp = Get-Date -Format 'yyyy-MM-dd_HHmm'
$dc    = $env:COMPUTERNAME

New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null

$checks = [ordered]@{
    'dcdiag'              = { dcdiag }
    'dcdiag-dns'          = { dcdiag /test:dns /v }
    'repadmin-replsummary'= { repadmin /replsummary }
    'repadmin-showrepl'   = { repadmin /showrepl }
    'fsmo'                = { netdom query fsmo }
    'w32tm-status'        = { w32tm /query /status }
}

foreach ($name in $checks.Keys) {
    $file = Join-Path $OutputPath "${stamp}_${dc}_${name}.txt"
    Write-Host "Running $name -> $file"
    & $checks[$name] 2>&1 | Out-File -FilePath $file -Encoding utf8
}

Write-Host "`nDone. Files written to $((Resolve-Path $OutputPath).Path)"
