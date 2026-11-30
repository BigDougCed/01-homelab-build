# Build Guide – NW-DC01 (Windows Server 2022)

**Purpose:** build the server that becomes the Northwind domain controller in stage 2 (see the README).
**Time:** about 1 hour, plus updates.
**Audience:** a technician who has not used Hyper-V before.

## Before you start

- [ ] Host runs Windows 10/11 **Pro, Enterprise or Education** (check with `winver`)
- [ ] Task Manager → Performance → CPU shows **Virtualization: Enabled**
- [ ] Hyper-V is enabled: `Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All`, then restart
- [ ] ISO downloaded from the Microsoft Evaluation Center and saved as `C:\HyperV\ISO\WS2022.iso`
- [ ] At least 60 GB free disk space and 4 GB RAM to spare

## 1. Create the VM

Either run [`scripts\New-LabVMs.ps1`](../scripts/New-LabVMs.ps1), or use Hyper-V Manager → **Action → New → Virtual Machine**:

| Setting | Value | Why |
|---|---|---|
| Name | `NW-DC01` | Follows the [naming standard](naming-standards.md) |
| Generation | 2 | UEFI and Secure Boot; required for modern Windows |
| Memory | 4096 MB (2048 MB if the host has 8 GB) | Enough for AD DS, DNS and DHCP |
| Network | Default Switch | Internet for updates and activation |
| Disk | 60 GB | OS + roles + logs |
| Install from | `WS2022.iso` | |

Then **Settings → Processor → 2** virtual processors.

![VM settings](../screenshots/02-dc01-settings.png)

## 2. Install Windows Server

1. Connect → Start → **press any key immediately** to boot from the DVD.
2. Language and keyboard → **Install now**.
3. Edition: **Windows Server 2022 Standard Evaluation (Desktop Experience)**.
4. **Custom: Install Microsoft Server Operating System only** → select the disk → Next.
5. Set a strong local **Administrator** password and store it in a password manager.

## 3. Post-install configuration

1. Sign in (VM window → **Action → Ctrl+Alt+Delete**).
2. Rename: Settings → System → About → **Rename this PC** → `NW-DC01` → restart.
   PowerShell alternative: `Rename-Computer -NewName "NW-DC01" -Restart`
3. Set the time zone: `Set-TimeZone -Id "W. Europe Standard Time"`
4. Run **Windows Update** until no updates are left. The evaluation must activate online within 10 days.
5. Eject the ISO: VM window → **Media → DVD Drive → Eject**.

## 4. Verify

Run in PowerShell **inside the VM**:

```powershell
hostname                                            # NW-DC01
Get-ComputerInfo -Property OsName, OsVersion        # Windows Server 2022 Standard Evaluation
slmgr /xpr                                          # shows the evaluation expiry date
Get-NetIPConfiguration                              # has an IP address and DNS server
Test-NetConnection microsoft.com -Port 443          # TcpTestSucceeded : True
```

![Verification output](../screenshots/04-dc01-verify.png)

## 5. Take a checkpoint

Hyper-V Manager → right-click **NW-DC01 → Checkpoint** → rename it `01-clean-install-updated`.

PowerShell (on the host): `Checkpoint-VM -Name "NW-DC01" -SnapshotName "01-clean-install-updated"`

## Troubleshooting

| Symptom | Fix |
|---|---|
| "No operating system was loaded" | Missed "press any key". Restart the VM, or move the DVD to the top in Settings → Firmware |
| No internet in the VM | Network adapter must be on Default Switch; run `ipconfig /renew` |
| Very slow | Lower RAM to 2048 MB, close other VMs |
| Evaluation shuts down every hour | It was not activated online within 10 days. Connect to the internet and run `slmgr /ato` |
