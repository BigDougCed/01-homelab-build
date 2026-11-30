#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Pre-flight checks + rename + domain join for a Windows 11 lab client.

.DESCRIPTION
    1. Shows the client's IP / DNS configuration
    2. Verifies the domain name resolves and the DC answers on LDAP (389)
    3. Renames the computer and joins the domain in one step, then restarts

.EXAMPLE
    .\Join-LabDomain.ps1 -NewName NW-WS-001
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidatePattern('^[A-Za-z0-9-]{1,15}$')][string]$NewName,
    [string]$DomainName = 'corp.northwind.internal',
    [string]$OUPath,                          # optional, e.g. 'OU=Workstations,OU=Computers,OU=Northwind,DC=corp,DC=northwind,DC=internal'
    [string]$ExpectedDns = '10.10.10.10'
)

$ErrorActionPreference = 'Stop'

Write-Host '--- Network configuration ---' -ForegroundColor Cyan
$config = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' } | Select-Object -First 1
if (-not $config) { throw 'No connected adapter with a default gateway. Check the VM switch / DHCP.' }

$ip  = $config.IPv4Address.IPAddress
$dns = $config.DNSServer | Where-Object AddressFamily -eq 2 | Select-Object -ExpandProperty ServerAddresses
Write-Host "IP: $ip   DNS: $($dns -join ', ')"

if ($ip -like '169.254.*') { throw 'APIPA address (169.254.x.x): DHCP server not reachable.' }
if ($dns -notcontains $ExpectedDns) {
    Write-Warning "DNS server is not $ExpectedDns. Domain join will probably fail. Fix DHCP option 006 or set DNS manually."
}

Write-Host '--- Pre-flight checks ---' -ForegroundColor Cyan
try {
    $srv = Resolve-DnsName "_ldap._tcp.dc._msdcs.$DomainName" -Type SRV -ErrorAction Stop |
           Where-Object Type -eq 'SRV' | Select-Object -First 1
    Write-Host "[OK] Domain controller found via DNS: $($srv.NameTarget)" -ForegroundColor Green
} catch {
    throw "Cannot resolve the DC SRV record for $DomainName. Check DNS. ($_)"
}

if (Test-NetConnection -ComputerName $srv.NameTarget -Port 389 -InformationLevel Quiet) {
    Write-Host '[OK] LDAP port 389 reachable' -ForegroundColor Green
} else {
    throw "LDAP port 389 on $($srv.NameTarget) not reachable (firewall / DC down?)."
}

if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Rename to $NewName and join $DomainName")) {
    $cred = Get-Credential -Message "Domain admin for $DomainName (e.g. NORTHWIND\Administrator)"
    $params = @{
        DomainName = $DomainName
        NewName    = $NewName
        Credential = $cred
        Restart    = $true
        Force      = $true
    }
    if ($OUPath) { $params.OUPath = $OUPath }
    Add-Computer @params
}
