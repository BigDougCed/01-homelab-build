<#
.SYNOPSIS
    Creates the Northwind lab VMs (domain controller + Windows 11 client) in Hyper-V.
.DESCRIPTION
    Builds two Generation 2 VMs with 2 vCPUs and 4 GB RAM, attaches the install ISO
    and sets it as the first boot device. The Windows 11 VM also gets a virtual TPM.
    Existing VMs are skipped, so the script is safe to run more than once.
.EXAMPLE
    .\New-LabVMs.ps1
    Creates NW-DC01 and NW-WS-001.
.EXAMPLE
    .\New-LabVMs.ps1 -ServerName "TEST-DC01" -ClientName "TEST-WS-001"
    Creates two test VMs with different names.
#>
#Requires -RunAsAdministrator

param(
    [string]$ServerName = "NW-DC01",
    [string]$ClientName = "NW-WS-001",
    [string]$IsoPath    = "C:\HyperV\ISO",
    [string]$VmPath     = "C:\HyperV\VMs",
    [string]$SwitchName = "Default Switch"
)

# What to build: one entry per VM
$vms = @(
    @{ Name = $ServerName; Iso = "WS2022.iso"; DiskGB = 60; Tpm = $false },
    @{ Name = $ClientName; Iso = "Win11.iso";  DiskGB = 64; Tpm = $true  }
)

foreach ($vm in $vms) {
    $name = $vm.Name
    $iso  = Join-Path $IsoPath $vm.Iso

    # Safety checks
    if (Get-VM -Name $name -ErrorAction SilentlyContinue) {
        Write-Warning "$name already exists - skipping."
        continue
    }
    if (-not (Test-Path $iso)) {
        Write-Warning "ISO not found at $iso - skipping $name."
        continue
    }

    Write-Host "Creating $name ..." -ForegroundColor Cyan

    # Folder, VM and virtual disk
    New-Item -ItemType Directory -Path "$VmPath\$name" -Force | Out-Null
    New-VM -Name $name -Generation 2 -MemoryStartupBytes 4GB -Path $VmPath `
        -NewVHDPath "$VmPath\$name\$name.vhdx" -NewVHDSizeBytes ($vm.DiskGB * 1GB) `
        -SwitchName $SwitchName | Out-Null

    # CPU, install DVD and boot order
    Set-VMProcessor -VMName $name -Count 2
    Add-VMDvdDrive  -VMName $name -Path $iso
    Set-VMFirmware  -VMName $name -FirstBootDevice (Get-VMDvdDrive -VMName $name)

    # Windows 11 needs a TPM
    if ($vm.Tpm) {
        Set-VMKeyProtector -VMName $name -NewLocalKeyProtector
        Enable-VMTPM       -VMName $name
    }

    Write-Host "$name created." -ForegroundColor Green
}

# Summary
Get-VM | Select-Object Name, State, Generation, ProcessorCount,
    @{ n = 'MemoryGB'; e = { $_.MemoryStartup / 1GB } } | Format-Table -AutoSize
