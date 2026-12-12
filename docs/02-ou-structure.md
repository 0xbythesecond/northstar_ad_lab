# 02 – OU Structure

**Domain:** `NMG.com`  **Date completed:** 12/10/2026

## Design

I created one Organizational Unit per department at the root of the domain. OUs **organize and manage** objects and are where Group Policy is targeted. Security groups (see [03](03-users-and-groups.md)) **grant access**. Each department's group lives inside that department's OU.

```
NMG.com
├── Finance     (Finance-Users)
├── HR          (HR-Users)
├── IT          (IT-Users)
└── Operations  (Operations-Users)
```

| OU | Distinguished name | Group | Purpose |
|---|---|---|---|
| Finance | `OU=Finance,DC=NMG,DC=com` | Finance-Users | User and computer accounts for the Finance department, which handles budgeting, accounting, payroll and financial reporting. |
| HR | `OU=HR,DC=NMG,DC=com` | HR-Users | User and computer accounts for Human Resources, which manages hiring, onboarding, employee records and benefits. Sensitive personnel data stays with HR staff. |
| IT | `OU=IT,DC=NMG,DC=com` | IT-Users | User and computer accounts for the IT department, which manages the network, servers, accounts and help desk. Members can be given admin tools and elevated permissions. |
| Operations | `OU=Operations,DC=NMG,DC=com` | Operations-Users | User and computer accounts for Operations, which runs daily business activities such as logistics, facilities and process management. |

> **Naming note:** The Operations group was first created as `Operation-Users` (visible in the earlier screenshots). I renamed it to `Operations-Users` to match the other groups. Renaming a group keeps its SID, so its members and permissions were unaffected.

## Steps performed

1. Opened **Active Directory Users and Computers** (`dsa.msc`).
2. Right-clicked `NMG.com` → **New → Organizational Unit**, and left **Protect container from accidental deletion** checked.
3. Repeated for each department, then created each department's security group inside its OU (**New → Group**, scope Global, type Security).

<details>
<summary>PowerShell equivalent</summary>

```powershell
"Finance","HR","IT","Operations" | ForEach-Object {
    New-ADOrganizationalUnit -Name $_ -Path "DC=NMG,DC=com" -ProtectedFromAccidentalDeletion $true
}
```
</details>

## Screenshots

Each OU after creation, holding its security group:

| Finance | HR |
|---|---|
| ![Finance OU](../screenshots/02-ou-finance.png) | ![HR OU](../screenshots/02-ou-hr.png) |
| **IT** | **Operations** |
| ![IT OU](../screenshots/02-ou-it.png) | ![Operations OU (before the rename)](../screenshots/02-ou-operations.png) |
