# Project 4 · Step 1 – Move the lab onto its own network

> **Status: planned for Project 4, not built yet.** In Project 1 both VMs use the Hyper-V *Default Switch*.
> Before building the domain, the lab moves to a private network that I control.

The script [`New-LabEnvironment.ps1`](../../scripts/New-LabEnvironment.ps1) creates:

1. An **internal virtual switch** `Northwind-LAN`
2. The host gateway IP `10.10.10.1` on that switch
3. A **NAT** (`New-NetNat`) so lab VMs reach the internet without touching my home network
4. Any lab VMs that don't exist yet (Generation 2, ISO attached, virtual TPM for Windows 11, Linux Secure Boot template for Ubuntu)

Existing VMs (`NW-DC01`, `NW-WS-001`) are skipped, so it is safe to run on the Project 1 lab.

## Run it

```powershell
# PowerShell as Administrator, in the scripts folder
# Preview first: -WhatIf shows what would happen without changing anything
.\New-LabEnvironment.ps1 -ServerIso C:\HyperV\ISO\WS2022.iso -ClientIso C:\HyperV\ISO\Win11.iso -SkipVM NW-WS-002,NW-LNX01 -WhatIf

# Then for real
.\New-LabEnvironment.ps1 -ServerIso C:\HyperV\ISO\WS2022.iso -ClientIso C:\HyperV\ISO\Win11.iso -SkipVM NW-WS-002,NW-LNX01
```

## Move the existing VMs to the new switch

```powershell
Connect-VMNetworkAdapter -VMName "NW-DC01", "NW-WS-001" -SwitchName "Northwind-LAN"
Get-VMNetworkAdapter -VMName "NW-DC01", "NW-WS-001" | Select-Object VMName, SwitchName
```

Take a checkpoint of both VMs first. Until the DC is configured (next step), the client gets a
**169.254.x.x (APIPA)** address because there is no DHCP server on the new network yet. That is expected,
and a good thing to screenshot for the networking project.

| Setting | Value |
|---|---|
| Subnet | `10.10.10.0/24` |
| Gateway (host NAT) | `10.10.10.1` |
| NW-DC01 | `10.10.10.10` (static, DNS server) |
| NW-LNX01 | `10.10.10.20` (static, Project 8) |
| DHCP scope | `10.10.10.100 – 10.10.10.200` |

Next: [Step 2 – Build the domain controller](02-domain-controller.md)
