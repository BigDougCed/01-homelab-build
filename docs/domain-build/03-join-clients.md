# Domain build · Step 3 – Join the Windows 11 clients to the domain

## With the script
Copy [`Join-LabDomain.ps1`](../../scripts/Join-LabDomain.ps1) to NW-WS-001 and run it as local administrator:

```powershell
.\Join-LabDomain.ps1 -NewName NW-WS-001
```

The script:
1. Checks that the client got a DHCP address from NW-DC01 and that NW-DC01 is its DNS server
2. Tests that the domain can be resolved (`Resolve-DnsName`) and that the DC answers on the LDAP port (389)
3. Renames the computer and joins `corp.northwind.internal` in one step (you're asked for a domain admin password)
4. Restarts

## Manually (good to know for interviews)
*Settings → System → About → Domain or workgroup → Change → Domain:* `corp.northwind.internal`

## Common problems
| Error | Cause | Fix |
|---|---|---|
| "An Active Directory Domain Controller for the domain could not be contacted" | Client uses the wrong DNS server | `ipconfig /all`: DNS must be 10.10.10.10. Run `ipconfig /release` and `ipconfig /renew` |
| No IP / 169.254.x.x | DHCP not authorised or scope inactive | On NW-DC01: `Get-DhcpServerInDC`, `Get-DhcpServerv4Scope` |
| "The trust relationship between this workstation and the primary domain failed" | Restored an old checkpoint of the client | `Test-ComputerSecureChannel -Repair -Credential NORTHWIND\Administrator` |

📸 Screenshot: NW-WS-001 → `whoami` and `nltest /dsgetdc:corp.northwind.internal` → `screenshots/04-client-joined.png`
