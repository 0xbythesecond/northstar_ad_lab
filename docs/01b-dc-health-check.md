# NGM-DC01 – Domain Controller Health Check (dcdiag)

Lab notes for a baseline `dcdiag` run against the first domain controller in the **NMG.com** lab forest.

| Item | Value |
|---|---|
| Domain controller | `NGM-DC01` |
| Domain / forest | `NMG.com` (single DC, single site: `Default-First-Site-Name`) |
| Host platform | Azure VM (internal DNS suffix `*.internal.cloudapp.net`) |
| Capture date | 2026-12-11 ~00:20 (server time, likely UTC) – about 10 minutes after boot |
| Tool | `dcdiag` |
| Raw output | [`logs/2026-12-11_NGM-DC01_dcdiag.txt`](../logs/2026-12-11_NGM-DC01_dcdiag.txt) |

> Note: the hostname is `NGM-DC01` but the domain is `NMG.com`. Check whether that mismatch is intentional or a typo.

## Summary

**The DC is healthy.** 25 of 26 tests passed. The one failure (`SystemLog`) comes from a single boot-time error that doesn't matter in a lab. The warnings are expected for a freshly promoted DC on Azure. Several of them point to useful hardening steps, listed below.

| Test | Result |
|---|---|
| Connectivity, Advertising, FrsEvent, DFSREvent, SysVolCheck | ✅ Pass |
| KccEvent | ✅ Pass (5 warnings) |
| KnowsOfRoleHolders, MachineAccount, NCSecDesc, NetLogons | ✅ Pass |
| ObjectsReplicated, Replications, RidManager, Services, VerifyReferences | ✅ Pass |
| **SystemLog** | ❌ **Fail** – 1 error, multiple warnings |
| Partition tests (ForestDnsZones, DomainDnsZones, Schema, Configuration, NMG) | ✅ Pass |
| Enterprise tests (LocatorCheck, Intersite) | ✅ Pass |

## Why SystemLog failed

`SystemLog` fails if the System log contains **any** error event from the last 24 hours. The only error is:

| Event ID | Source | Message | Assessment |
|---|---|---|---|
| 46 (`0xC004002E`) | volmgr | Crash dump initialization failed | Common on Azure VMs when there is no page file on the OS disk or the page file sits on the temp (D:) disk. It only matters if you need kernel crash dumps. |

## Warnings explained

### Disk / AD database
| Event ID | Message | Meaning / action |
|---|---|---|
| 1539 (`0x80000603`) | AD DS could not disable the disk write cache | AD DS tries to turn off write caching to protect the database (ntds.dit). |
| 32 (`0x80040020`) ×3 | Write cache enabled on `Harddisk0` | Same cause. **Best practice on Azure:** keep NTDS, logs and SYSVOL on a separate **data disk with host caching set to None**, not on the OS disk. |
| 2170 (`0x8000087A`) | Generation ID change detected | Normal after first boot, or after a VM is restored, redeployed or resized. AD's VM-GenerationID safeguard handled it. |

### Security hardening (audit mode)
| Event ID | Message | Meaning / action |
|---|---|---|
| 3051 (`0x80000BEB`) | Per-attribute authorization not enforced on LDAP add | Part of the KB5008383 AD hardening changes (CVE-2021-42291). The DC is in audit/warning mode. Nothing is blocked. |
| 3054 (`0x80000BEE`) | Implicit owner privileges allowed for `nTSecurityDescriptor` | Same hardening rollout, also audit mode. |
| 6038 (`0x1796`) | NTLM authentication in use | Informational, logged once per boot. Useful as a starting point for NTLM auditing or reduction. |

### Certificates / LDAPS
| Event ID | Message | Meaning / action |
|---|---|---|
| 1220 (`0x800004C4`) | LDAP over SSL unavailable – no certificate | No server authentication certificate is installed, so LDAPS on port 636 is off. |
| 36886 (`0x9016`) ×5 | No suitable default server credential (Schannel) | Same root cause. **Fix:** deploy AD CS (Enterprise CA) or install a cert with Server Authentication EKU in the DC's personal store. |

### Time service
| Event ID | Message | Meaning / action |
|---|---|---|
| 12 (`0xC`) | PDC emulator has no time source above it | The forest-root PDC needs an external time source. |
| 144 (`0x90`) | Time service stopped advertising as good time source | Result of the warning above. |

Fix (run on the PDC emulator):
```powershell
w32tm /config /manualpeerlist:"time.windows.com,0x8" /syncfromflags:manual /reliable:yes /update
Restart-Service w32time
w32tm /query /status
```
> On Azure, also check how the Hyper-V time provider (`VMICTimeProvider`) interacts with NTP on the PDC.

### Miscellaneous / benign
| Event ID | Message | Meaning / action |
|---|---|---|
| 1014 (`0x3F6`) ×2 | DNS timeout for `_ldap._tcp.dc._msdcs.<azure-suffix>` | Logged during boot before the DNS Server service was up. One-time and transient. Make sure the NIC's DNS points to the DC itself (or `127.0.0.1` as secondary) and that the Azure VNet DNS settings point to the DC. |
| 10154 (`0x727AA`) | WinRM failed to create WSMAN SPNs | Common and usually harmless. Can be fixed with `setspn -S WSMAN/NGM-DC01.NMG.com NGM-DC01` and `setspn -S WSMAN/NGM-DC01 NGM-DC01`. |
| 10016 (`0x2720`) ×2 | DCOM Local Activation permission | Known noise. Microsoft says it is safe to ignore. |

## Follow-up checklist

- [ ] Move NTDS database, logs and SYSVOL to a data disk with host caching = None (or note this as a lab-only exception)
- [ ] Configure an external NTP source on the PDC emulator
- [ ] Deploy a certificate for LDAPS (AD CS lab is a good next step)
- [ ] Verify DNS client settings on the DC NIC and on the Azure VNet
- [ ] Optional: register the WinRM SPNs
- [ ] Optional: configure a page file so crash dumps work
- [ ] Re-run `../scripts/Capture-DCHealth.ps1` and compare with this baseline

## Capturing a new run

```powershell
# From an elevated PowerShell prompt on the DC
.\scripts\Capture-DCHealth.ps1
```

This writes timestamped `dcdiag`, `repadmin` and FSMO output into `logs/`. You can commit each run so the repo history shows how the DC changed over time.

## Before pushing to a public repo

The logs contain hostnames, the domain name and an Azure internal DNS suffix. That is low risk for a lab, but you can redact them (e.g. `NMG.com` → `lab.local`) if the repo is public. Never commit credentials, exported certs or `ntds.dit`.
