# Northstar Medical Group – Active Directory Build & Help Desk Lab

> **TL;DR:** Northstar Medical Group had 200+ employees and no central control over who could access what. I built its Active Directory foundation from scratch. That meant a domain controller, the `NMG.com` domain, department OUs, security groups and 15 users. I then resolved a real-world access ticket (NMG-0047) against it, and documented every step with screenshots.

**Skills shown:** Active Directory Domain Services · DNS · Organizational Units · Security groups · User provisioning · Least-privilege access · `dcdiag` health checks · Ticket troubleshooting & documentation · PowerShell

---

## 1. The problem

**Northstar Medical Group** is a healthcare organization with more than 200 employees across **Finance, HR, IT and Operations**. Each department needs different access, but Northstar had nothing in place to manage it:

- **No domain controller:** there was no central authority for sign-ins, permissions or policy.
- **No structure:** a previous MSP had added users at random, so nobody could say who should have access to what.
- **Compliance risk:** in a medical organization, unclear access means failed audits and possible exposure of sensitive data.
- **Manual overhead:** without central management, every role change meant updating each system by hand, and forgotten accounts left security gaps.

**The goal:** build a single source of truth for identity and access. Every employee gets one account, organized by department, with access granted through groups, so that a role change is made **once** and takes effect everywhere.

### Why Active Directory
Active Directory is the standard identity system in most enterprises. A user created in AD is one identity that works across the whole network. It carries that person's group memberships and the policies applied to them. The **domain controller** is the server that holds the directory, checks every sign-in, and applies policy. **OUs** let different departments have different rules (for example, stricter password or MFA policies for Finance), and **security groups** decide what each person can reach.

### Approach
Everything was built in an isolated **virtual machine lab** first, which is standard practice. Mistakes cost nothing there, and the design can be tested before anything touches production.

| Phase | Goal | Outcome |
|---|---|---|
| 1 – Infrastructure | Create the VM and install Windows Server | Server `NGM-DC01` ready |
| 2 – Active Directory | Install AD DS, promote to DC, create `NMG.com` | Working domain + DNS |
| 3 – Organize | Department OUs, security groups, users | 4 OUs · 4 groups · 15 users |
| 4 – Operate | Resolve ticket NMG-0047 | User transferred with no leftover access |
| 5 – Document | Screenshots, health check, write-ups | This repository |

> **Scope note:** This is a single-DC lab. In production you would run at least two domain controllers for redundancy.

## 2. What I built

| Component | Details |
|---|---|
| Domain controller | `NGM-DC01` – Windows Server on an Azure VM, running AD DS + DNS |
| Domain / forest | `NMG.com` (single forest, single domain, single site) |
| Organizational Units | Finance, HR, IT, Operations |
| Security groups | Finance-Users, HR-Users, IT-Users, Operations-Users |
| Users | 15 accounts, each in a department OU and that department's group |
| Health baseline | `dcdiag`: 25 of 26 tests passed |
| Ticket resolved | **NMG-0047**: moved Jane Cooper from Operations to HR |

```
NMG.com
├── Domain Controllers ── NGM-DC01
├── Finance     ── Finance-Users    ── David Chen, Karen Mills, Lisa Park, Robert Hayes
├── HR          ── HR-Users         ── James Whitfield, Jane Cooper*, Michelle Grant, Sandra Torres
├── IT          ── IT-Users         ── Aisha Coleman, Marcus Johnson, Priya Patel, Tyler Brooks
└── Operations  ── Operations-Users ── Brian Foster, Carlos Rivera, Natalie Ross
                                       * moved from Operations by ticket NMG-0047
```

## 3. How I solved it

### Step 1 – Build the domain
I installed AD DS on the server, promoted it to the first domain controller of a new forest called `NMG.com`, and ran `dcdiag` to check its health. → [docs/01-domain-setup.md](docs/01-domain-setup.md)

![The new NMG.com domain in Active Directory Users and Computers](screenshots/01-domain-nmg-com.png)

### Step 2 – Create one OU per department
Each department got its own OU so its users and computers can be managed and targeted with Group Policy on their own. I also created a security group inside each OU. → [docs/02-ou-structure.md](docs/02-ou-structure.md)

![Finance OU with its Finance-Users security group](screenshots/02-ou-finance.png)

### Step 3 – Provision users and group memberships
I created 15 user accounts in their department OUs and added each one to the department's security group. Access to resources goes to the group, so onboarding someone only means adding them to the right group. → [docs/03-users-and-groups.md](docs/03-users-and-groups.md)

![Full directory tree with all four departments and their users](screenshots/03-full-directory-tree.png)

![Finance-Users group members](screenshots/04-group-members-finance-users.png)

### Step 4 – Resolve ticket NMG-0047
Jane Cooper transferred from Operations to HR. Her account was still in the Operations OU and in the Operation-Users group, so she had Operations access and no HR access. I used an existing HR employee's account as a reference, moved Jane's account to the HR OU, added her to HR-Users, and removed her from the Operations group. → [docs/04-ticket-NMG-0047.md](docs/04-ticket-NMG-0047.md)

| Before | After |
|---|---|
| ![Jane Cooper member of Operation-Users](screenshots/05-NMG-0047-1-before-jane-cooper-member-of.png) | ![Jane Cooper now in Domain Users and HR-Users only](screenshots/05-NMG-0047-5-jane-cooper-member-of-after.png) |

### Final state
All four departments with consistent group names, and Jane Cooper in HR:

![Final directory tree](screenshots/06-final-directory-tree.png)

## 4. Results

- A working AD domain with central sign-in and DNS
- A department structure ready for Group Policy
- Access controlled through security groups (least privilege)
- A health baseline, with known warnings documented and a follow-up list → [docs/01b-dc-health-check.md](docs/01b-dc-health-check.md)
- Ticket NMG-0047 resolved, with screenshots before and after the change
- Group names standardized (`Operation-Users` renamed to `Operations-Users`)

## 5. What I learned

> 🔶 *Starter points. Edit them so they sound like you.*

- OUs and security groups do different jobs: OUs **organize and apply policy**, groups **grant access**.
- Moving a user to a new OU does **not** change their group memberships. Those have to be updated separately, or the user keeps access from their old role.
- Comparing against a known-good user (Michelle Grant in HR) is a quick way to confirm what "correct" looks like.
- How to read `dcdiag` output and tell real problems from expected warnings.

## Repository layout

```
├── README.md            ← you are here
├── docs/
│   ├── 01-domain-setup.md
│   ├── 01b-dc-health-check.md
│   ├── 02-ou-structure.md
│   ├── 03-users-and-groups.md
│   └── 04-ticket-NMG-0047.md
├── screenshots/         ← 19 screenshots, numbered by stage
├── logs/                ← raw dcdiag output
└── scripts/             ← PowerShell to capture health checks and export AD inventory
```

---

*Built as part of the TotalThreat Northstar lab series.* 🔶 *Edit or remove this line if it doesn't apply.*
