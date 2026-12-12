# 03 – Users and Security Groups

**Domain:** `NMG.com`  **Date completed:** 12/10/2026

## Security groups

> `Operations-Users` was originally created as `Operation-Users`. Earlier screenshots show the old name.

All groups are **Security** groups and sit in their department's OU.

| Group | OU | Members (initial build) | Purpose |
|---|---|---|---|
| Finance-Users | Finance | 4 | Access to finance shares and applications |
| HR-Users | HR | 3 | Access to personnel records and HR systems |
| IT-Users | IT | 4 | Access to admin tools and IT resources |
| Operations-Users | Operations | 4 | Access to operational shared resources |

## User list (initial build: 15 users)

| # | Name | OU | Group |
|---|---|---|---|
| 1 | David Chen | Finance | Finance-Users |
| 2 | Karen Mills | Finance | Finance-Users |
| 3 | Lisa Park | Finance | Finance-Users |
| 4 | Robert Hayes | Finance | Finance-Users |
| 5 | James Whitfield | HR | HR-Users |
| 6 | Michelle Grant | HR | HR-Users |
| 7 | Sandra Torres | HR | HR-Users |
| 8 | Aisha Coleman | IT | IT-Users |
| 9 | Marcus Johnson | IT | IT-Users |
| 10 | Priya Patel | IT | IT-Users |
| 11 | Tyler Brooks | IT | IT-Users |
| 12 | Brian Foster | Operations | Operations-Users |
| 13 | Carlos Rivera | Operations | Operations-Users |
| 14 | Jane Cooper | Operations | Operations-Users |
| 15 | Natalie Ross | Operations | Operations-Users |

> After ticket **NMG-0047**, Jane Cooper is in the **HR** OU and the **HR-Users** group. See [04-ticket-NMG-0047.md](04-ticket-NMG-0047.md).
>
> Every user is also a member of `Domain Users` (the default primary group). Passwords are not documented here and must never be committed.

To add usernames and job titles, run `../scripts/Export-ADInventory.ps1` on the DC. It writes `logs/users-table.md`, which you can paste here.

## Steps performed

1. Created each user in their department OU (**New → User**).
2. Added each user to their department group (group **Properties → Members → Add**).
3. Checked each group's **Members** tab.

<details>
<summary>PowerShell equivalent</summary>

```powershell
New-ADUser -Name "David Chen" -SamAccountName dchen -UserPrincipalName dchen@NMG.com `
  -Path "OU=Finance,DC=NMG,DC=com" -AccountPassword (Read-Host -AsSecureString) -Enabled $true
Add-ADGroupMember -Identity Finance-Users -Members dchen
```
</details>

## Screenshots

### Full directory tree
![All OUs, users and groups](../screenshots/03-full-directory-tree.png)

### Users in each OU
| Finance | HR |
|---|---|
| ![Finance users](../screenshots/03-users-finance.png) | ![HR users](../screenshots/03-users-hr.png) |
| **IT** | **Operations** |
| ![IT users](../screenshots/03-users-it.png) | ![Operations users](../screenshots/03-users-operations.png) |

### Group memberships
| Finance-Users | HR-Users | IT-Users |
|---|---|---|
| ![Finance-Users members](../screenshots/04-group-members-finance-users.png) | ![HR-Users members](../screenshots/04-group-members-hr-users.png) | ![IT-Users members](../screenshots/04-group-members-it-users.png) |

> 🔶 Missing: the **Operations-Users → Members** tab. Save it as `../screenshots/04-group-members-operations-users.png` and add it here.

### Final state (after NMG-0047 and the group rename)
![Final directory tree](../screenshots/06-final-directory-tree.png)
