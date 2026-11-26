<p align="center"><img src="assets/banner.svg" alt="Homelab Build" width="100%"></p>

<p align="center"><a href="https://github.com/BigDougCed/01-homelab-build/actions/workflows/ci.yml"><img src="https://github.com/BigDougCed/01-homelab-build/actions/workflows/ci.yml/badge.svg" alt="CI"></a> <img src="https://img.shields.io/badge/Hyper--V-0078D4?style=flat-square&logo=microsoft&logoColor=white" alt="Hyper-V"> <img src="https://img.shields.io/badge/Windows_Server_2022-0078D4?style=flat-square&logo=windows&logoColor=white" alt="Windows Server 2022"> <img src="https://img.shields.io/badge/Windows_11-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 11"> <img src="https://img.shields.io/badge/PowerShell-5391FE?style=flat-square&logo=powershell&logoColor=white" alt="PowerShell"></p>

> [!NOTE]
> **Kurzfassung (DE):** Aufbau einer virtuellen Testumgebung für die fiktive Firma *NordLicht Handel GmbH* (25 Mitarbeitende) mit Hyper-V: Domänencontroller (Windows Server 2022) mit AD DS, DNS und DHCP, Windows-11-Clients in der Domäne und ein Ubuntu-Server. Die Umgebung wird per PowerShell erstellt und ist die Basis für alle weiteren Portfolio-Projekte (02–10).

This lab is the foundation for my IT portfolio. It simulates the IT of a small company so that every other project (Active Directory, PowerShell, Intune, ticketing, monitoring…) runs on the same realistic environment.

## Scenario
**NordLicht Handel GmbH** (fictional): a 25-person wholesale company in Erfurt with departments for Management, Sales, Accounting, Warehouse and IT. The company needs a central login, shared drives, managed Windows 11 laptops and an IT help desk.

## Lab design

```mermaid
flowchart TB
    NET((Internet))
    HOST["Hyper-V host<br/>NAT gateway 10.10.10.1"]
    subgraph LAB["vSwitch LabNAT · 10.10.10.0/24"]
        DC01["DC01 · Windows Server 2022<br/>AD DS · DNS · DHCP · File shares<br/>10.10.10.10"]
        CL01["CL01 · Windows 11<br/>Sales · DHCP"]
        CL02["CL02 · Windows 11<br/>Accounting · DHCP"]
        LNX01["LNX01 · Ubuntu 24.04<br/>Monitoring · Zammad<br/>10.10.10.20"]
    end
    NET --- HOST --- DC01 & CL01 & CL02 & LNX01
    CL01 -. "logon · DNS · GPO" .-> DC01
    CL02 -. "logon · DNS · GPO" .-> DC01
    LNX01 -. "monitors" .-> DC01
    classDef server fill:#0B1F3A,stroke:#5FB3FF,color:#fff
    classDef client fill:#123B6D,stroke:#5FB3FF,color:#fff
    class DC01,LNX01 server
    class CL01,CL02 client
```

| VM | OS | vCPU | RAM | Disk | Role |
|---|---|---|---|---|---|
| DC01 | Windows Server 2022 (Desktop Experience) | 2 | 4 GB | 60 GB | AD DS, DNS, DHCP, file server |
| CL01 | Windows 11 Enterprise | 2 | 4 GB | 64 GB | Domain client (Sales) |
| CL02 | Windows 11 Enterprise | 2 | 4 GB | 64 GB | Domain client (Accounting), optional |
| LNX01 | Ubuntu Server 24.04 LTS | 1 | 2 GB | 30 GB | Monitoring & backup (project 09) |

| Setting | Value |
|---|---|
| Domain (FQDN) | `corp.nordlicht.internal` |
| NetBIOS name | `NORDLICHT` |
| Subnet | `10.10.10.0/24` |
| Gateway (host NAT) | `10.10.10.1` |
| DNS server | `10.10.10.10` (DC01), forwarders 1.1.1.1 and 9.9.9.9 |
| DHCP scope | `10.10.10.100 – 10.10.10.200` |

The `.internal` top-level domain is reserved for private networks, so it can never clash with a real internet domain.

## How it was built

| Step | Guide | Script |
|---|---|---|
| 1. Prepare host and download ISOs | [docs/01-host-preparation.md](docs/01-host-preparation.md) | – |
| 2. Create the virtual switch, NAT and VMs | [docs/02-create-vms.md](docs/02-create-vms.md) | [`New-LabEnvironment.ps1`](scripts/New-LabEnvironment.ps1) |
| 3. Build the domain controller (AD DS, DNS, DHCP) | [docs/03-domain-controller.md](docs/03-domain-controller.md) | [`Install-LabDomainController.ps1`](scripts/Install-LabDomainController.ps1) |
| 4. Join the Windows 11 clients to the domain | [docs/04-join-clients.md](docs/04-join-clients.md) | [`Join-LabDomain.ps1`](scripts/Join-LabDomain.ps1) |
| 5. Test and troubleshoot | [docs/05-verification.md](docs/05-verification.md) | – |

## Results / proof
Screenshots from my lab are in [`screenshots/`](screenshots/):

- [ ] Hyper-V Manager showing all VMs running
- [ ] `Get-ADDomain` output on DC01
- [ ] DHCP console with active leases for CL01/CL02
- [ ] CL01 logged in as a domain user (`whoami` → `nordlicht\…`)
- [ ] `nslookup` and `ping` tests from the client

## What I learned / troubleshooting notes
<!-- Fill in after building: real problems you hit and how you fixed them. Recruiters love this section. -->
- _Example: Windows 11 wouldn't install until I enabled a virtual TPM on the VM (`Enable-VMTPM`)._
- _Example: the client couldn't find the domain because its DNS pointed to the router instead of DC01._

## Skills shown
Hyper-V · Windows Server 2022 · AD DS · DNS · DHCP · Windows 11 · PowerShell · network design · documentation

---

<p align="center"><sub><a href="https://github.com/BigDougCed">IT portfolio</a> &nbsp;·&nbsp; <a href="https://github.com/BigDougCed/02-active-directory-gpo">02 Active Directory &amp; Group Policy</a></sub></p>
