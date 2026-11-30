# Naming Standards – Northwind Lab

Consistent names make devices and accounts easy to find, script and support.
Every project in this portfolio follows these rules.

## Company and domain

| Item | Value |
|---|---|
| Company | Northwind Lab (fictional) |
| AD domain (Project 4) | `corp.northwind.internal` (`.internal` is reserved for private networks, so it can never clash with a real internet domain) |
| NetBIOS name | `NORTHWIND` |
| Microsoft 365 tenant (Project 6) | `<trial-name>.onmicrosoft.com` |

## Computer names

Format: `NW-<TYPE>-<NUMBER>` · Maximum 15 characters (the NetBIOS limit) · Capital letters, no spaces.

| Type | Code | Example |
|---|---|---|
| Domain controller | DC | `NW-DC01` |
| Member server | SRV | `NW-SRV01` |
| Workstation / laptop | WS | `NW-WS-001` |
| Linux server | LNX | `NW-LNX01` |
| Printer | PRN | `NW-PRN-001` |

## User accounts

| Item | Format | Example |
|---|---|---|
| Username (sAMAccountName) | `firstname.lastname`, lowercase | `anna.schmidt` |
| Duplicate name | add a number | `anna.schmidt2` |
| UPN / email | `firstname.lastname@corp.northwind.internal` | `anna.schmidt@corp.northwind.internal` |
| Admin account (separate from daily account) | `adm-firstname.lastname` | `adm-anna.schmidt` |
| Service account | `svc-<purpose>` | `svc-backup` |
| Display name | `Firstname Lastname` | `Anna Schmidt` |

**Rule:** IT staff use their normal account for email and browsing, and the `adm-` account only for admin tasks.

## Groups

Format: `<Scope>-<Department or resource>-<Access>`

| Group type | Example | Used for |
|---|---|---|
| Department (global) | `GG-Sales` | Everyone in Sales |
| Resource access (domain local) | `DL-Share-Sales-RW` | Read/write on the Sales share |
| Role | `GG-Helpdesk-L1` | Password reset and unlock rights |

## Organizational Units (Project 4)

```text
corp.northwind.internal
└── Northwind
    ├── Users
    │   ├── IT
    │   ├── Sales
    │   ├── Finance
    │   └── HR
    ├── Computers
    │   ├── Workstations
    │   └── Servers
    ├── Groups
    ├── Service Accounts
    └── Disabled
```

## IP plan

| Network | Range | Purpose |
|---|---|---|
| Hyper-V `Default Switch` | Assigned by Hyper-V (changes) | Internet access during the build (Project 1) |
| Hyper-V `Northwind-LAN` (Project 4) | `10.10.10.0/24` | Private domain network, NAT to the internet via the host |

| Address | Device |
|---|---|
| 10.10.10.1 | Gateway (Hyper-V host NAT) |
| 10.10.10.10 | NW-DC01 (static; DNS and DHCP server) |
| 10.10.10.20 | NW-LNX01 (static; Project 8) |
| 10.10.10.11–10.10.10.49 | Other servers (static) |
| 10.10.10.100–10.10.10.200 | DHCP scope for workstations |

## Files and screenshots

- Screenshots: `<number>-<what-it-shows>.png`, for example `03-apipa-before.png`
- Tickets: `TKT-<4-digit number>-<short-description>.md`
- Scripts: PowerShell Verb-Noun, for example `New-BulkADUsers.ps1`
- Checkpoints: `<number>-<state>`, for example `01-clean-install-updated`
