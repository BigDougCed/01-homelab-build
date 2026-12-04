<p align="center"><img src="assets/banner.svg" alt="Homelab Build" width="100%"></p>

<p align="center"><a href="https://github.com/BigDougCed/01-homelab-build/actions/workflows/ci.yml"><img src="https://github.com/BigDougCed/01-homelab-build/actions/workflows/ci.yml/badge.svg" alt="CI"></a> <img src="https://img.shields.io/badge/Hyper--V-0078D4?style=flat-square&logo=microsoft&logoColor=white" alt="Hyper-V"> <img src="https://img.shields.io/badge/Windows_Server_2022-0078D4?style=flat-square&logo=windows&logoColor=white" alt="Windows Server 2022"> <img src="https://img.shields.io/badge/Windows_11-0078D4?style=flat-square&logo=windows11&logoColor=white" alt="Windows 11"> <img src="https://img.shields.io/badge/PowerShell-5391FE?style=flat-square&logo=powershell&logoColor=white" alt="PowerShell"></p>

> [!NOTE]
> **Kurzfassung (DE):** Aufbau einer virtuellen Testumgebung für die fiktive Firma *Northwind Handel GmbH* (25 Mitarbeitende) mit Hyper-V: ein Windows-Server-2022-Server (künftiger Domänencontroller) und ein Windows-11-Enterprise-Client mit virtuellem TPM. Die VMs werden per PowerShell erstellt und sind die Basis für alle weiteren Portfolio-Projekte (02–10).

A small virtual office for **Northwind Handel GmbH**, a fictional 25-person wholesale company in Erfurt, built on one Windows laptop with Hyper-V.
Every later project in my IT support portfolio runs on this lab: networking, Active Directory, PowerShell automation, Microsoft 365/Intune and troubleshooting.

<!-- Screenshot to add: Hyper-V Manager showing NW-DC01 and NW-WS-001, saved as screenshots/01-hyperv-manager-vms.png, then put this line back:
![Hyper-V Manager with both lab VMs](screenshots/01-hyperv-manager-vms.png) -->

## What I built

- Enabled Hyper-V and built two Generation 2 VMs from Microsoft evaluation ISOs
- **NW-DC01**: Windows Server 2022 Standard Evaluation (Desktop Experience), the future domain controller
- **NW-WS-001**: Windows 11 Enterprise Evaluation with a virtual TPM 2.0 and Secure Boot, a typical user PC
- Automated the VM build with PowerShell: [`scripts/New-LabVMs.ps1`](scripts/New-LabVMs.ps1)
- Wrote a [naming standard](docs/naming-standards.md) that every later project follows
- Wrote build guides a new technician could follow, and a [new-PC setup checklist](checklists/new-pc-setup-checklist.md)
- Took clean checkpoints so I can break things on purpose in later projects and roll back

## Lab today (stage 1: VMs built)

```mermaid
flowchart LR
    NET((Internet))
    subgraph HOST["Host laptop · Windows 11 + Hyper-V"]
        SW["Default Switch<br/>NAT + DHCP from Hyper-V"]
        DC["NW-DC01 · Windows Server 2022<br/>2 vCPU · 4 GB · 60 GB"]
        WS["NW-WS-001 · Windows 11 Enterprise<br/>2 vCPU · 4 GB · 64 GB · vTPM"]
    end
    NET --- SW
    SW --- DC
    SW --- WS
    classDef server fill:#0B1F3A,stroke:#5FB3FF,color:#fff
    classDef client fill:#123B6D,stroke:#5FB3FF,color:#fff
    class DC server
    class WS client
```

| VM | OS | vCPU | RAM | Disk | Network | Role |
|---|---|---|---|---|---|---|
| NW-DC01 | Windows Server 2022 Standard Eval (Desktop Experience) | 2 | 4 GB | 60 GB | Default Switch | Future domain controller, DNS, DHCP |
| NW-WS-001 | Windows 11 Enterprise Eval | 2 | 4 GB | 64 GB | Default Switch | User workstation |

## How it was built

| Step | Guide | Script |
|---|---|---|
| 1. Prepare the host and download the ISOs | [docs/01-host-preparation.md](docs/01-host-preparation.md) | – |
| 2. Build the server NW-DC01 | [docs/02-build-nw-dc01.md](docs/02-build-nw-dc01.md) | [`New-LabVMs.ps1`](scripts/New-LabVMs.ps1) |
| 3. Build the Windows 11 client NW-WS-001 | [docs/03-build-nw-ws-001.md](docs/03-build-nw-ws-001.md) | [`New-LabVMs.ps1`](scripts/New-LabVMs.ps1) |
| Standards | [docs/naming-standards.md](docs/naming-standards.md) | – |
| Handover | [checklists/new-pc-setup-checklist.md](checklists/new-pc-setup-checklist.md) | – |

## Automated VM build

`New-LabVMs.ps1` builds the lab VMs (Generation 2, 2 vCPU, 4 GB RAM, virtual TPM for Windows 11).
It checks for existing VMs and missing ISOs before creating anything, so it is safe to run more than once.
I tested it with throwaway names, then deleted the test VMs:

```powershell
.\New-LabVMs.ps1 -ServerName "TEST-DC01" -ClientName "TEST-WS-001"
```

![Test run](screenshots/new-labvms-test-run.png)
![Skips existing VMs](screenshots/new-labvms-skip-existing.png)

Every push is checked by [CI](.github/workflows/ci.yml): all scripts must parse and pass PSScriptAnalyzer.

## Problems I solved along the way

| Problem | Cause | Fix |
|---|---|---|
| `Set-ExecutionPolicy` "not found" | I was in Command Prompt, not PowerShell | Opened a PowerShell tab; now I check for the `PS` prompt |
| Execution policy change "overridden" | Group Policy enforces `RemoteSigned` | Checked with `Get-ExecutionPolicy -List`; `RemoteSigned` still allows local scripts |
| Script reported "ISO not found" | ISOs were still in Downloads with their original names | Moved and renamed them to `C:\HyperV\ISO\WS2022.iso` and `Win11.iso` |
| Folder path didn't match | German Windows shows `C:\Programme`, but the real path is `C:\Program Files` | Used real paths in PowerShell; kept new lab files outside Program Files |

## Next: the domain (stage 2, planned, not built yet)

The lab moves to its own network, `Northwind-LAN` (10.10.10.0/24), and NW-DC01 becomes the domain controller
for `corp.northwind.internal`. The scripts and guides are prepared:

| Step | Guide | Script |
|---|---|---|
| 1. Private lab network with NAT | [docs/domain-build/01-lab-network.md](docs/domain-build/01-lab-network.md) | [`New-LabEnvironment.ps1`](scripts/New-LabEnvironment.ps1) |
| 2. Domain controller (AD DS, DNS, DHCP) | [docs/domain-build/02-domain-controller.md](docs/domain-build/02-domain-controller.md) | [`Install-LabDomainController.ps1`](scripts/Install-LabDomainController.ps1) |
| 3. Join the Windows 11 clients | [docs/domain-build/03-join-clients.md](docs/domain-build/03-join-clients.md) | [`Join-LabDomain.ps1`](scripts/Join-LabDomain.ps1) |
| 4. Verify | [docs/domain-build/04-verification.md](docs/domain-build/04-verification.md) | – |

## What I'd do differently

- Keep all lab files in `C:\HyperV` from the start. My first two VMs live under `C:\Program Files\HyperV`, which works but is a protected folder.
- Build with the script first, and use the GUI only to check the result.

## Skills shown

Hyper-V · Windows Server 2022 · Windows 11 Enterprise · UEFI / Secure Boot / TPM 2.0 · PowerShell · checkpoints · naming standards · technical documentation · Git and CI

---
<p align="center"><sub><a href="https://github.com/BigDougCed">Portfolio</a> &nbsp;·&nbsp; <a href="https://github.com/BigDougCed/02-active-directory-gpo">02 Active Directory &amp; GPO</a></sub></p>
