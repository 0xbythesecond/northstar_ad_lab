<#
.SYNOPSIS
    Exports the OU structure, users and group memberships for lab documentation.
.DESCRIPTION
    Writes CSV files to logs\ so they can be committed alongside screenshots.
    Exports no passwords or secrets. Run on the DC (or any host with RSAT AD tools).
#>
[CmdletBinding()]
param(
    [string[]]$Departments = @('Finance','HR','IT','Operations'),
    [string]$OutputPath    = (Join-Path $PSScriptRoot '..\logs')
)

Import-Module ActiveDirectory
New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
$domainDN = (Get-ADDomain).DistinguishedName

# OUs
Get-ADOrganizationalUnit -Filter * -Properties ProtectedFromAccidentalDeletion |
    Select-Object Name, DistinguishedName, ProtectedFromAccidentalDeletion |
    Export-Csv (Join-Path $OutputPath 'ous.csv') -NoTypeInformation

# Users in each department OU
$users = foreach ($d in $Departments) {
    Get-ADUser -SearchBase "OU=$d,$domainDN" -Filter * -Properties Title, Department, Enabled, MemberOf |
        Select-Object @{n='OU';e={$d}}, Name, SamAccountName, UserPrincipalName, Title, Department, Enabled,
                      @{n='Groups';e={($_.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=' }) -join '; '}}
}
$users | Export-Csv (Join-Path $OutputPath 'users.csv') -NoTypeInformation

# Group membership
$members = foreach ($d in $Departments) {
    $g = "$d-Users"
    Get-ADGroupMember -Identity $g | Select-Object @{n='Group';e={$g}}, Name, SamAccountName, objectClass
}
$members | Export-Csv (Join-Path $OutputPath 'group-membership.csv') -NoTypeInformation

# Markdown table you can paste into docs/03-users-and-groups.md
$md = @('| Name | Username | OU | Groups | Title |', '|---|---|---|---|---|')
$md += $users | ForEach-Object { "| $($_.Name) | $($_.SamAccountName) | $($_.OU) | $($_.Groups) | $($_.Title) |" }
$md | Out-File (Join-Path $OutputPath 'users-table.md') -Encoding utf8

Write-Host "Exported $(@($users).Count) users to $((Resolve-Path $OutputPath).Path)"
