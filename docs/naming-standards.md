# Naming Standards – Northwind

Consistent names make devices and accounts easy to find, script and support.
Every project in this portfolio follows these rules.

## Company and domain

| Item | Value |
|---|---|
| Company | Northwind Handel GmbH (fictional 25-person wholesale company in Erfurt) |
| Short name | Northwind |
| AD domain (built in this repo, stage 2) | `corp.northwind.internal` (`.internal` is reserved for private networks, so it can never clash with a real internet domain) |
| NetBIOS name | `NORTHWIND` |
| Microsoft 365 tenant ([project 04](https://github.com/BigDougCed/04-m365-entra-id)) | `northwind-lab.onmicrosoft.com` |

## Computer names

Servers: `NW-<TYPE><2 digits>` (`NW-DC01`) · Clients: `NW-<TYPE>-<3 digits>` (`NW-WS-001`) · Maximum 15 characters (the NetBIOS limit) · Capital letters, no spaces.

| Type | Code | Example |
|---|---|---|
| Domain controller | DC | `NW-DC01` |
| Member server | SRV | `NW-SRV01` |
| Workstation | WS | `NW-WS-001` |
| Laptop | NB | `NW-NB-001` |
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

Access is granted **only through groups** (AGDLP). Full details in [project 02](https://github.com/BigDougCed/02-active-directory-gpo).

| Group type | Pattern | Example | Used for |
|---|---|---|---|
| Global (role / department) | `GG_<Department or role>` | `GG_Sales`, `GG_IT_Admins` | Everyone in Sales; IT admins |
| Domain local (permission) | `DL_<Resource>_<Object>_<R/M/F>` | `DL_FS_Sales_M` | Modify rights on the Sales file share |
| GPO | `C_` (computer) / `U_` (user) + purpose | `C_Screen_Lock` | Group Policy Objects |

## Organizational Units ([project 02](https://github.com/BigDougCed/02-active-directory-gpo))

```text
corp.northwind.internal
└── Northwind
    ├── Users
    │   ├── Management
    │   ├── Sales
    │   ├── Accounting
    │   ├── Warehouse
    │   └── IT
    ├── Computers
    │   ├── Workstations
    │   └── Laptops
    ├── Servers
    ├── Groups
    │   ├── Global          (GG_ groups)
    │   └── DomainLocal     (DL_ groups)
    ├── ServiceAccounts
    └── Disabled
```

## IP plan

| Network | Range | Purpose |
|---|---|---|
| Hyper-V `Default Switch` | Assigned by Hyper-V (changes) | Internet access during the VM build (stage 1) |
| Hyper-V `Northwind-LAN` (stage 2) | `10.10.10.0/24` | Private domain network, NAT to the internet via the host |

| Address | Device |
|---|---|
| 10.10.10.1 | Gateway (Hyper-V host NAT) |
| 10.10.10.10 | NW-DC01 (static; DNS and DHCP server) |
| 10.10.10.20 | NW-LNX01 (static; project 09) |
| 10.10.10.11–10.10.10.49 | Other servers (static) |
| 10.10.10.100–10.10.10.200 | DHCP scope for workstations |

## Files and screenshots

- Screenshots: `<number>-<what-it-shows>.png`, for example `03-apipa-before.png`
- Tickets: `TKT-<4-digit number>-<short-description>.md`
- Scripts: PowerShell Verb-Noun, for example `New-BulkADUsers.ps1`
- Checkpoints: `<number>-<state>`, for example `01-clean-install-updated`
