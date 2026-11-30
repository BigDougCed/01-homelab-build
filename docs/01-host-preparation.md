# Step 1 – Prepare the Hyper-V host

## Requirements
- Windows 10/11 **Pro, Enterprise or Education** (Hyper-V is not included in Windows Home; on Home, use VirtualBox instead and follow the same design)
- CPU with virtualisation enabled in the BIOS/UEFI (Intel VT-x / AMD-V)
- At least **16 GB RAM** (8 GB works if you only run NW-DC01 + NW-WS-001 at the same time)
- About **200 GB** of free SSD space

## Enable Hyper-V
Open PowerShell **as Administrator**:

```powershell
# Check that virtualisation is available
Get-ComputerInfo -Property "HyperV*"

# Enable Hyper-V and its management tools, then restart
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All
Restart-Computer
```

## Download the installation media (free evaluation versions)
| Software | Where | Notes |
|---|---|---|
| Windows Server 2022 | Microsoft Evaluation Center | 180-day evaluation, choose the ISO |
| Windows 11 Enterprise | Microsoft Evaluation Center | 90-day evaluation |
| Ubuntu Server 24.04 LTS | ubuntu.com/download/server | Free |

Save the ISOs in `C:\HyperV\ISO\` and rename them `WS2022.iso` and `Win11.iso`.

> **German Windows:** File Explorer shows `C:\Programme`, but the real path PowerShell uses is `C:\Program Files`. Keep lab files in `C:\HyperV`, outside Program Files, to avoid permission problems.

> Evaluation licences are fine for a lab. Take checkpoints so you can roll back instead of reinstalling.
