# Domain build · Step 2 – Build the domain controller (NW-DC01)

Copy [`Install-LabDomainController.ps1`](../../scripts/Install-LabDomainController.ps1) to NW-DC01, for example with *Enhanced Session* copy and paste or `Copy-VMFile`. Run it in an **elevated** PowerShell in three phases. The server restarts after phases 1 and 2.

## Phase 1 – Prepare (name and static IP)
```powershell
.\Install-LabDomainController.ps1 -Phase Prepare
```
- Renames the server to `NW-DC01`
- Sets the static IP `10.10.10.10/24`, gateway `10.10.10.1`
- Sets the DNS server to `127.0.0.1` (a DC should use itself for DNS)
- Restarts

## Phase 2 – Promote to domain controller
```powershell
.\Install-LabDomainController.ps1 -Phase Promote
```
- Installs the **AD DS** role and management tools
- Creates the new forest `corp.northwind.internal` with integrated DNS
- Asks for the **DSRM (Directory Services Restore Mode) password**. Store it safely; you need it for AD disaster recovery
- Restarts automatically

## Phase 3 – Configure DNS and DHCP
Log in as `NORTHWIND\Administrator`, then:
```powershell
.\Install-LabDomainController.ps1 -Phase Configure
```
- Adds DNS forwarders (1.1.1.1, 9.9.9.9) for internet name resolution
- Creates the **reverse lookup zone** `10.10.10.in-addr.arpa`
- Installs **DHCP**, authorises it in AD, creates the scope `10.10.10.100–200` with router, DNS server and DNS domain options

## Why these choices?
| Decision | Reason |
|---|---|
| DC uses itself (127.0.0.1) for DNS | AD depends on DNS SRV records; external DNS servers don't know the domain |
| Forwarders instead of root hints | Faster and more predictable for a small company |
| DHCP on the DC | Fine for a small site; in larger companies DHCP usually runs on a separate server or the firewall |
| Reverse zone | Needed for `nslookup` on IP addresses and for clean troubleshooting |

📸 Screenshots:
- `Get-ADDomain` output → `screenshots/03-get-addomain.png`
- DNS Manager with forward and reverse zones → `screenshots/03-dns-zones.png`
- DHCP console with the scope → `screenshots/03-dhcp-scope.png`
