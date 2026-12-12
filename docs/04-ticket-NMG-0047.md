# 04 – Ticket NMG-0047: Department transfer (Operations → HR)

| Field | Value |
|---|---|
| Ticket ID | NMG-0047 |
| Date resolved | 12/10/2026 |
| User | Jane Cooper |
| Request | Transfer from Operations to HR |
| Category | Account management / access change |
| Status | ✅ Resolved |

## Issue

Jane Cooper moved from the Operations department to HR. Her AD account still reflected her old role:

- Account located in the **Operations** OU
- Member of **Operation-Users** (since renamed Operations-Users), so she still had Operations access
- Not a member of **HR-Users**, so she had no access to HR resources

## Investigation

| # | What I checked | Where | Finding |
|---|---|---|---|
| 1 | Jane Cooper's current group memberships | Jane Cooper → Properties → **Member Of** | Domain Users, **Operations-Users** |
| 2 | What a correctly set-up HR user looks like | Michelle Grant → Properties → **Member Of** | Domain Users, **HR-Users** |
| 3 | Jane's OU | ADUC tree | Still in **Operations** |

**Root cause:** The account had not been updated after the department change. Moving a user (or changing their role) doesn't update group memberships on its own.

## Resolution

1. Moved Jane Cooper's account from the **Operations** OU to the **HR** OU (right-click → **Move**, or drag and drop).
2. Added Jane Cooper to **HR-Users**.
3. Removed Jane Cooper from **Operations-Users** so she no longer has access from her old role.

<details>
<summary>PowerShell equivalent</summary>

```powershell
$u = Get-ADUser -Filter "Name -eq 'Jane Cooper'"
Move-ADObject -Identity $u.DistinguishedName -TargetPath "OU=HR,DC=NMG,DC=com"
Add-ADGroupMember    -Identity "HR-Users"        -Members $u.SamAccountName
Remove-ADGroupMember -Identity "Operations-Users" -Members $u.SamAccountName -Confirm:$false
Get-ADPrincipalGroupMembership $u.SamAccountName | Select-Object Name
```
</details>

## Verification

- Jane Cooper now appears in the HR OU and no longer in Operations (see the final tree below).
- The **HR-Users** member list shows Jane Cooper next to James Whitfield, Michelle Grant and Sandra Torres.
- Jane's **Member Of** tab now shows only `Domain Users` and `HR-Users`. Her Operations access is gone.

## Prevention / follow-up

- Add a step to the transfer checklist: **move the OU, add the new group, remove the old group**, then confirm with the user.
- Ask the user to sign out and back in so their access token picks up the new groups.

## Screenshots

**1. Before:** Jane Cooper is still a member of Operation-Users
![Jane Cooper Member Of before](../screenshots/05-NMG-0047-1-before-jane-cooper-member-of.png)

**2. Reference:** Michelle Grant shows the correct HR membership
![Michelle Grant Member Of](../screenshots/05-NMG-0047-2-reference-michelle-grant.png)

**3. Fix:** Jane Cooper moved into the HR OU
![Jane Cooper in HR OU](../screenshots/05-NMG-0047-3-jane-cooper-moved-to-hr-ou.png)

**4. After:** HR-Users now includes Jane Cooper
![HR-Users members after](../screenshots/05-NMG-0047-4-hr-users-members-after.png)

**5. Confirmed:** Jane Cooper is now a member of Domain Users and HR-Users only
![Jane Cooper Member Of after](../screenshots/05-NMG-0047-5-jane-cooper-member-of-after.png)

**6. Final directory:** Jane Cooper in HR, Operations down to three users
![Final directory tree](../screenshots/06-final-directory-tree.png)
