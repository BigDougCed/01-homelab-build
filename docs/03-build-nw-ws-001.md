# Build Guide – NW-WS-001 (Windows 11 Enterprise)

**Purpose:** build a standard user workstation for the Northwind lab.
**Time:** about 1 hour, plus updates.
**Audience:** a technician who has not used Hyper-V before.

## Before you start

- [ ] Hyper-V is enabled on the host (see the [server build guide](02-build-nw-dc01.md))
- [ ] ISO downloaded from the Microsoft Evaluation Center (**Enterprise**, not LTSC) and saved as `C:\HyperV\ISO\Win11.iso`
- [ ] 64 GB free disk space and 4 GB RAM to spare

## 1. Create the VM

Either run [`scripts\New-LabVMs.ps1`](../scripts/New-LabVMs.ps1), or use Hyper-V Manager → **Action → New → Virtual Machine**:

| Setting | Value | Why |
|---|---|---|
| Name | `NW-WS-001` | Follows the [naming standard](naming-standards.md) |
| Generation | 2 | Windows 11 requires UEFI + Secure Boot |
| Memory | 4096 MB, **not** less | Windows 11 setup refuses under 4 GB |
| Network | Default Switch | |
| Disk | 64 GB | Windows 11 minimum |
| Install from | `Win11.iso` | |

**Before first start:** Settings → **Security** → tick **Enable Trusted Platform Module**, keep Secure Boot on.
Settings → Processor → **2**.

![TPM enabled](../screenshots/05-ws001-tpm.png)

## 2. Install Windows 11

1. Connect → Start → **press any key immediately**.
2. Language → **Install Windows 11** → accept the licence → select the disk.
3. Out-of-box setup: region and keyboard.
4. At the Microsoft account screen: **Sign-in options → Domain join instead**, then create a local account
   (for example `labadmin`). The PC joins the domain in Project 4.
5. Answer the privacy questions with everything **off**. That is the privacy-first default I'd use for company PCs.

## 3. Post-install configuration

1. Rename: `Rename-Computer -NewName "NW-WS-001" -Restart` (PowerShell as admin, inside the VM).
2. Run **Windows Update** until nothing is left.
3. Eject the ISO: VM window → **Media → DVD Drive → Eject**.
4. Work through the [new-PC setup checklist](../checklists/new-pc-setup-checklist.md).

## 4. Verify

Run in PowerShell **inside the VM**:

```powershell
hostname                                            # NW-WS-001
Get-ComputerInfo -Property OsName, OsVersion        # Windows 11 Enterprise Evaluation
Get-Tpm | Select-Object TpmPresent, TpmReady        # True / True
Confirm-SecureBootUEFI                              # True
Get-BitLockerVolume -MountPoint C:                  # shows protection status (enabled later via Intune)
```

![Verification output](../screenshots/06-ws001-verify.png)

## 5. Take a checkpoint

Right-click **NW-WS-001 → Checkpoint** → rename it `01-clean-install-updated`.

## Troubleshooting

| Symptom | Fix |
|---|---|
| "This PC can't run Windows 11" | Enable TPM in Settings → Security; set memory to 4096 MB; use Generation 2 |
| No "Domain join instead" option | Disconnect the network adapter during setup, then choose "I don't have internet" |
| Display is small or no clipboard | Use **View → Enhanced Session** in the VM window |
