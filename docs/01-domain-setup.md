# 01 – Domain Setup

**Date completed:** 12/10/2026

## Environment

| Item | Value |
|---|---|
| Server name | `NGM-DC01` |
| Host | Azure VM |
| Roles installed | Active Directory Domain Services, DNS Server |
| Domain / forest | `NMG.com` (Northstar Medical Group) |
| Site | `Default-First-Site-Name` |
| FSMO roles | All five held by `NGM-DC01` (single-DC forest) |

## Steps performed

1. Deployed the Windows Server VM and set the computer name to `NGM-DC01`.
2. Installed the **Active Directory Domain Services** role (Server Manager → Add Roles and Features).
3. Promoted the server to a domain controller: **Add a new forest** → root domain `NMG.com`, DNS Server and Global Catalog selected.
4. Set the DSRM password and finished the wizard. The server rebooted.
5. Signed in as `NMG\Administrator` and confirmed the domain in **Active Directory Users and Computers**.
6. Ran `dcdiag` to capture a health baseline → see [01b-dc-health-check.md](01b-dc-health-check.md).

<details>
<summary>PowerShell equivalent</summary>

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "NMG.com" -InstallDns
```
</details>

## Verification

| Check | Result |
|---|---|
| `dcdiag` | 25 of 26 tests passed. The one failure, `SystemLog`, is a benign boot event |
| Replication / FSMO / SYSVOL / NetLogon | Passed |

## Notes

- `NMG` stands for **N**orthstar **M**edical **G**roup. The server was named `NGM-DC01` (letters transposed). Renaming a domain controller is possible but involved, so the name was kept for the lab and is noted here.
- Single domain controller by design for the lab. Production would use two or more for redundancy.

## Screenshots

The new domain right after promotion, showing only the default containers:

![NMG.com domain](../screenshots/01-domain-nmg-com.png)
