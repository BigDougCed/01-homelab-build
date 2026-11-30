#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Builds NW-DC01 for corp.northwind.internal in three phases: Prepare, Promote, Configure.

.DESCRIPTION
    Prepare   : rename to NW-DC01, static IPv4, DNS -> 127.0.0.1, restart
    Promote   : install AD DS, create new forest with integrated DNS, restart (automatic)
    Configure : DNS forwarders, reverse lookup zone, DHCP role + authorisation + scope

    No passwords are stored in this script. The DSRM password is requested interactively.

.EXAMPLE
    .\Install-LabDomainController.ps1 -Phase Prepare
    .\Install-LabDomainController.ps1 -Phase Promote
    .\Install-LabDomainController.ps1 -Phase Configure
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ValidateSet('Prepare', 'Promote', 'Configure')][string]$Phase,
    [string]$ComputerName   = 'NW-DC01',
    [string]$IPAddress      = '10.10.10.10',
    [int]$PrefixLength      = 24,
    [string]$Gateway        = '10.10.10.1',
    [string]$DomainName     = 'corp.northwind.internal',
    [string]$NetbiosName    = 'NORTHWIND',
    [string[]]$Forwarders   = @('1.1.1.1', '9.9.9.9'),
    [string]$ReverseNetwork = '10.10.10.0/24',
    [string]$ScopeId        = '10.10.10.0',
    [string]$ScopeStart     = '10.10.10.100',
    [string]$ScopeEnd       = '10.10.10.200',
    [string]$SubnetMask     = '255.255.255.0'
)

$ErrorActionPreference = 'Stop'
function Write-Step($msg) { Write-Host "[*] $msg" -ForegroundColor Cyan }

switch ($Phase) {

    'Prepare' {
        $nic = Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1
        if (-not $nic) { throw 'No active network adapter found.' }

        if ($PSCmdlet.ShouldProcess($nic.Name, "Set static IP $IPAddress/$PrefixLength")) {
            Write-Step "Configuring $($nic.Name) with $IPAddress/$PrefixLength, gateway $Gateway"
            Set-NetIPInterface -InterfaceIndex $nic.ifIndex -Dhcp Disabled
            Get-NetIPAddress -InterfaceIndex $nic.ifIndex -AddressFamily IPv4 -ErrorAction SilentlyContinue |
                Remove-NetIPAddress -Confirm:$false
            Get-NetRoute -InterfaceIndex $nic.ifIndex -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue |
                Remove-NetRoute -Confirm:$false
            New-NetIPAddress -InterfaceIndex $nic.ifIndex -IPAddress $IPAddress `
                             -PrefixLength $PrefixLength -DefaultGateway $Gateway | Out-Null
            Set-DnsClientServerAddress -InterfaceIndex $nic.ifIndex -ServerAddresses '127.0.0.1'
        }

        if ($env:COMPUTERNAME -ne $ComputerName -and $PSCmdlet.ShouldProcess($env:COMPUTERNAME, "Rename to $ComputerName and restart")) {
            Write-Step "Renaming computer to $ComputerName and restarting"
            Rename-Computer -NewName $ComputerName -Restart
        } else {
            Write-Step 'Name already correct. Continue with -Phase Promote.'
        }
    }

    'Promote' {
        if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Install AD DS role')) {
            Write-Step 'Installing AD DS role and management tools'
            Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools | Out-Null
        }

        if ($PSCmdlet.ShouldProcess($DomainName, 'Create new forest (server restarts)')) {
            Write-Step "Creating forest $DomainName ($NetbiosName)"
            $dsrm = Read-Host -AsSecureString 'Enter a DSRM (Directory Services Restore Mode) password'
            Import-Module ADDSDeployment
            Install-ADDSForest `
                -DomainName $DomainName `
                -DomainNetbiosName $NetbiosName `
                -InstallDns `
                -SafeModeAdministratorPassword $dsrm `
                -Force
            # Server restarts automatically
        }
    }

    'Configure' {
        # --- DNS ---
        if ($PSCmdlet.ShouldProcess('DNS', "Set forwarders $($Forwarders -join ', ')")) {
            Write-Step 'Setting DNS forwarders'
            Set-DnsServerForwarder -IPAddress $Forwarders
        }

        $reverseZoneName = ($ReverseNetwork.Split('/')[0].Split('.')[2, 1, 0] -join '.') + '.in-addr.arpa'
        if (-not (Get-DnsServerZone -Name $reverseZoneName -ErrorAction SilentlyContinue)) {
            if ($PSCmdlet.ShouldProcess($reverseZoneName, 'Create AD-integrated reverse lookup zone')) {
                Write-Step "Creating reverse zone $reverseZoneName"
                Add-DnsServerPrimaryZone -NetworkId $ReverseNetwork -ReplicationScope Domain -DynamicUpdate Secure
                # Register the DC's own PTR record
                ipconfig /registerdns | Out-Null
            }
        }

        # --- DHCP ---
        if ($PSCmdlet.ShouldProcess($env:COMPUTERNAME, 'Install and authorise DHCP')) {
            Write-Step 'Installing DHCP role'
            Install-WindowsFeature -Name DHCP -IncludeManagementTools | Out-Null
            netsh dhcp add securitygroups | Out-Null
            Restart-Service DHCPServer

            $fqdn = "$env:COMPUTERNAME.$DomainName".ToLower()
            if (-not (Get-DhcpServerInDC | Where-Object DnsName -eq $fqdn)) {
                Write-Step "Authorising DHCP server $fqdn in AD"
                Add-DhcpServerInDC -DnsName $fqdn -IPAddress $IPAddress
            }

            # Tell Server Manager the post-install configuration is complete
            Set-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12' -Name 'ConfigurationState' -Value 2
        }

        if (-not (Get-DhcpServerv4Scope -ScopeId $ScopeId -ErrorAction SilentlyContinue)) {
            if ($PSCmdlet.ShouldProcess($ScopeId, "Create DHCP scope $ScopeStart-$ScopeEnd")) {
                Write-Step "Creating DHCP scope $ScopeStart - $ScopeEnd"
                Add-DhcpServerv4Scope -Name 'Northwind-LAN' -StartRange $ScopeStart -EndRange $ScopeEnd `
                                      -SubnetMask $SubnetMask -LeaseDuration (New-TimeSpan -Days 8) -State Active
                Set-DhcpServerv4OptionValue -ScopeId $ScopeId -Router $Gateway `
                                            -DnsServer $IPAddress -DnsDomain $DomainName
            }
        }

        Write-Step 'Summary'
        Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode | Format-List
        Get-DnsServerForwarder | Select-Object IPAddress | Format-List
        Get-DhcpServerv4Scope | Format-Table ScopeId, Name, StartRange, EndRange, State
    }
}
