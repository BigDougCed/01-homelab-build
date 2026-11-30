# Screenshots

Add screenshots here with these exact names so the links in the README and guides work.

## Stage 1: VMs (now)

| File | What to capture | Where |
|---|---|---|
| `01-hyperv-manager-vms.png` | Hyper-V Manager with NW-DC01 and NW-WS-001 | Host laptop |
| `02-dc01-settings.png` | NW-DC01 → Settings (memory and processors visible) | Host laptop |
| `04-dc01-verify.png` | Output of the verify commands in `docs/02-build-nw-dc01.md` | Inside NW-DC01 |
| `05-ws001-tpm.png` | NW-WS-001 → Settings → Security with TPM ticked | Host laptop |
| `06-ws001-verify.png` | Output of the verify commands in `docs/03-build-nw-ws-001.md` | Inside NW-WS-001 |
| `new-labvms-test-run.png` | `New-LabVMs.ps1` creating TEST-DC01 and TEST-WS-001 | Host laptop |
| `new-labvms-skip-existing.png` | The "already exists - skipping" warnings | Host laptop |

## Stage 2: domain (later)

| File | What to capture |
|---|---|
| `03-get-addomain.png` | PowerShell on NW-DC01: `Get-ADDomain` |
| `03-dns-zones.png` | DNS Manager: forward and reverse zones |
| `03-dhcp-scope.png` | DHCP console: scope + address leases |
| `04-client-joined.png` | NW-WS-001: `whoami` + `nltest /dsgetdc:corp.northwind.internal` |

**Before uploading:** hide or blur anything personal: your real public IP, product keys, your email, and your Windows username in file paths (`C:\Users\<name>\...`).
