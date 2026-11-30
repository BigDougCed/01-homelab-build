#Requires -RunAsAdministrator
#Requires -Modules Hyper-V
<#
.SYNOPSIS
    Creates the Northwind homelab on a Hyper-V host: NAT switch + NW-DC01, NW-WS-001, NW-WS-002, NW-LNX01.

.DESCRIPTION
    - Internal vSwitch "Northwind-LAN" with host gateway 10.10.10.1 and a NetNat for internet access
    - Generation 2 VMs with dynamic memory, ISO attached and set as first boot device
    - Virtual TPM for Windows 11 clients, Microsoft UEFI CA Secure Boot template for Linux
    Safe to run more than once: existing switch/NAT/VMs are skipped.

.EXAMPLE
    .\New-LabEnvironment.ps1 -ServerIso C:\HyperV\ISO\WS2022.iso -ClientIso C:\HyperV\ISO\Win11.iso -LinuxIso C:\HyperV\ISO\ubuntu.iso -WhatIf

.EXAMPLE
    .\New-LabEnvironment.ps1 -ServerIso C:\HyperV\ISO\WS2022.iso -ClientIso C:\HyperV\ISO\Win11.iso -SkipVM NW-WS-002,NW-LNX01
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Leaf })][string]$ServerIso,
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Leaf })][string]$ClientIso,
    [ValidateScript({ Test-Path $_ -PathType Leaf })][string]$LinuxIso,
    [string]$LabPath       = 'C:\HyperV\VMs',
    [string]$SwitchName    = 'Northwind-LAN',
    [string]$NatName       = 'Northwind-NAT',
    [string]$NatPrefix     = '10.10.10.0/24',
    [string]$HostGatewayIP = '10.10.10.1',
    [string[]]$SkipVM      = @()
)

$ErrorActionPreference = 'Stop'

$vmDefinitions = @(
    @{ Name = 'NW-DC01';   Iso = $ServerIso; Cpu = 2; RamGB = 4; DiskGB = 60; Type = 'WindowsServer' }
    @{ Name = 'NW-WS-001'; Iso = $ClientIso; Cpu = 2; RamGB = 4; DiskGB = 64; Type = 'Windows11' }
    @{ Name = 'NW-WS-002'; Iso = $ClientIso; Cpu = 2; RamGB = 4; DiskGB = 64; Type = 'Windows11' }
    @{ Name = 'NW-LNX01';  Iso = $LinuxIso;  Cpu = 1; RamGB = 2; DiskGB = 30; Type = 'Linux' }
)

# --- 1. Virtual switch + host gateway IP + NAT --------------------------------
if (-not (Get-VMSwitch -Name $SwitchName -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($SwitchName, 'Create internal virtual switch')) {
        New-VMSwitch -Name $SwitchName -SwitchType Internal | Out-Null
        Write-Host "[+] Created switch $SwitchName" -ForegroundColor Green
    }
} else { Write-Host "[=] Switch $SwitchName already exists" }

$prefixLength = [int]($NatPrefix.Split('/')[1])
$hostAdapter  = Get-NetAdapter -Name "vEthernet ($SwitchName)" -ErrorAction SilentlyContinue
if ($hostAdapter -and -not (Get-NetIPAddress -InterfaceIndex $hostAdapter.ifIndex -IPAddress $HostGatewayIP -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($hostAdapter.Name, "Assign $HostGatewayIP/$prefixLength")) {
        New-NetIPAddress -InterfaceIndex $hostAdapter.ifIndex -IPAddress $HostGatewayIP -PrefixLength $prefixLength | Out-Null
        Write-Host "[+] Host gateway $HostGatewayIP configured" -ForegroundColor Green
    }
}

if (-not (Get-NetNat -Name $NatName -ErrorAction SilentlyContinue)) {
    if ($PSCmdlet.ShouldProcess($NatPrefix, 'Create NetNat')) {
        New-NetNat -Name $NatName -InternalIPInterfaceAddressPrefix $NatPrefix | Out-Null
        Write-Host "[+] NAT $NatName for $NatPrefix created" -ForegroundColor Green
    }
} else { Write-Host "[=] NAT $NatName already exists" }

# --- 2. Virtual machines ------------------------------------------------------
foreach ($def in $vmDefinitions) {
    $name = $def.Name

    if ($SkipVM -contains $name) { Write-Host "[-] Skipping $name (requested)"; continue }
    if (-not $def.Iso)           { Write-Host "[-] Skipping $name (no ISO given)"; continue }
    if (Get-VM -Name $name -ErrorAction SilentlyContinue) { Write-Host "[=] VM $name already exists"; continue }

    if (-not $PSCmdlet.ShouldProcess($name, "Create VM ($($def.Type), $($def.Cpu) vCPU, $($def.RamGB) GB RAM, $($def.DiskGB) GB disk)")) { continue }

    $vmPath  = Join-Path $LabPath $name
    $vhdPath = Join-Path $vmPath "$name.vhdx"

    New-VM -Name $name -Generation 2 -Path $LabPath `
           -MemoryStartupBytes ([int64]$def.RamGB * 1GB) `
           -NewVHDPath $vhdPath -NewVHDSizeBytes ([int64]$def.DiskGB * 1GB) `
           -SwitchName $SwitchName | Out-Null

    Set-VMProcessor -VMName $name -Count $def.Cpu
    Set-VMMemory    -VMName $name -DynamicMemoryEnabled $true `
                    -MinimumBytes 1GB -MaximumBytes ([int64]$def.RamGB * 1GB)
    Set-VM          -Name $name -CheckpointType Standard -AutomaticCheckpointsEnabled $false

    Add-VMDvdDrive  -VMName $name -Path $def.Iso
    $dvd = Get-VMDvdDrive -VMName $name
    Set-VMFirmware  -VMName $name -FirstBootDevice $dvd

    switch ($def.Type) {
        'Windows11' {
            # Windows 11 needs TPM 2.0 + Secure Boot
            Set-VMKeyProtector -VMName $name -NewLocalKeyProtector
            Enable-VMTPM       -VMName $name
        }
        'Linux' {
            # Ubuntu boots with the Microsoft UEFI CA template, not the Windows one
            Set-VMFirmware -VMName $name -SecureBootTemplate 'MicrosoftUEFICertificateAuthority'
        }
    }

    Write-Host "[+] Created VM $name" -ForegroundColor Green
}

Write-Host "`nDone. Next: start each VM, install the OS, then follow docs/domain-build/02-domain-controller.md" -ForegroundColor Cyan
Get-VM | Where-Object Name -in $vmDefinitions.Name | Format-Table Name, State, ProcessorCount, @{n='RAM(GB)';e={$_.MemoryStartup/1GB}}
