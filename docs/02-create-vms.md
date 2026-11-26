# Step 2 – Create the virtual network and VMs

The script [`New-LabEnvironment.ps1`](../scripts/New-LabEnvironment.ps1) creates:

1. An **internal virtual switch** `LabNAT`
2. The host gateway IP `10.10.10.1` on that switch
3. A **NAT** (`New-NetNat`) so the lab VMs can reach the internet without touching your home network
4. The VMs DC01, CL01, CL02 and LNX01 as Generation 2 VMs, with the ISO attached and set as the first boot device
5. A **virtual TPM** for the Windows 11 VMs (Windows 11 requires TPM 2.0)
6. The correct Secure Boot template for the Ubuntu VM

## Run it
```powershell
# PowerShell as Administrator, in the scripts folder
Set-ExecutionPolicy -Scope Process Bypass

# Preview first: -WhatIf shows what would happen without changing anything
.\New-LabEnvironment.ps1 -ServerIso C:\ISO\WS2022.iso -ClientIso C:\ISO\Win11.iso -LinuxIso C:\ISO\ubuntu-24.04.iso -WhatIf

# Then run it for real
.\New-LabEnvironment.ps1 -ServerIso C:\ISO\WS2022.iso -ClientIso C:\ISO\Win11.iso -LinuxIso C:\ISO\ubuntu-24.04.iso
```

Use `-SkipVM CL02,LNX01` if your PC has little RAM.

## Install the operating systems
1. Start DC01 in Hyper-V Manager → *Connect* → press a key to boot from DVD.
2. Choose **Windows Server 2022 Standard Evaluation (Desktop Experience)**.
3. Set a strong local Administrator password and note it in your password manager, **not** in this repo.
4. Install CL01/CL02 with Windows 11 Enterprise. During setup, choose *Domain join instead* (or *Sign-in options → Offline account*) to create a local account.
5. Install Ubuntu Server on LNX01 with a static IP `10.10.10.20/24`, gateway `10.10.10.1`, DNS `10.10.10.10`, and enable OpenSSH.

## Checkpoint
After each OS install, take a checkpoint:
```powershell
Checkpoint-VM -Name DC01 -SnapshotName "01 - clean OS install"
```

📸 Screenshot: Hyper-V Manager with all VMs → `screenshots/01-hyperv-manager.png`
