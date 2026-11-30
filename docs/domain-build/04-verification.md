# Domain build · Step 4 – Verification checklist

Run these tests after the build. Each one is also a common 1st/2nd-level troubleshooting command.

## On NW-DC01
```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-ADDomainController | Select-Object HostName, IPv4Address, IsGlobalCatalog
dcdiag /q                          # no output = no errors
Get-DnsServerForwarder
Get-DhcpServerv4Lease -ScopeId 10.10.10.0
Resolve-DnsName _ldap._tcp.dc._msdcs.corp.northwind.internal -Type SRV
```

## On NW-WS-001
```cmd
ipconfig /all
nslookup corp.northwind.internal
nslookup 10.10.10.10
ping nw-dc01
nltest /dsgetdc:corp.northwind.internal
gpresult /r
whoami
```

## Expected results
| Test | Expected |
|---|---|
| `dcdiag /q` | No errors |
| SRV record query | Returns `nw-dc01.corp.northwind.internal` |
| Client IP | 10.10.10.100–200, DNS 10.10.10.10 |
| `nslookup 10.10.10.10` | Resolves to `nw-dc01.corp.northwind.internal` (reverse zone works) |
| `whoami` | `northwind\<user>` |

## Final checkpoint
```powershell
Get-VM NW-DC01, NW-WS-001 | Checkpoint-VM -SnapshotName "02 - domain ready"
```
