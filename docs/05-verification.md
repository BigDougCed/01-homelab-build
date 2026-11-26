# Step 5 – Verification checklist

Run these tests after the build. Each one is also a common 1st/2nd-level troubleshooting command.

## On DC01
```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-ADDomainController | Select-Object HostName, IPv4Address, IsGlobalCatalog
dcdiag /q                          # no output = no errors
Get-DnsServerForwarder
Get-DhcpServerv4Lease -ScopeId 10.10.10.0
Resolve-DnsName _ldap._tcp.dc._msdcs.corp.nordlicht.internal -Type SRV
```

## On CL01
```cmd
ipconfig /all
nslookup corp.nordlicht.internal
nslookup 10.10.10.10
ping dc01
nltest /dsgetdc:corp.nordlicht.internal
gpresult /r
whoami
```

## Expected results
| Test | Expected |
|---|---|
| `dcdiag /q` | No errors |
| SRV record query | Returns `dc01.corp.nordlicht.internal` |
| Client IP | 10.10.10.100–200, DNS 10.10.10.10 |
| `nslookup 10.10.10.10` | Resolves to `dc01.corp.nordlicht.internal` (reverse zone works) |
| `whoami` | `nordlicht\<user>` |

## Final checkpoint
```powershell
Get-VM DC01, CL01 | Checkpoint-VM -SnapshotName "02 - domain ready"
```
