# New PC Setup Checklist

Use this before handing a computer to a user. Tick every item and record the result in the ticket.

**Ticket:** TKT-____ · **Computer name:** ________ · **Serial number:** ________
**User:** ________ · **Technician:** ________ · **Date:** ________

## 1. Hardware and firmware

- [ ] Physical check: no damage, charger, docking station or cables included
- [ ] UEFI/BIOS: Secure Boot **on**, TPM 2.0 **on**, virtualization **on**
- [ ] Firmware/BIOS updated to the latest version from the manufacturer
- [ ] Asset tag attached and recorded in the inventory

## 2. Operating system

- [ ] Correct Windows edition installed (Enterprise / Pro)
- [ ] Computer renamed per the naming standard (`NW-WS-###`)
- [ ] Windows is activated
- [ ] All Windows updates and driver updates installed, restarted afterwards
- [ ] Time zone and region correct

## 3. Identity and management

- [ ] Joined to the domain **or** enrolled in Intune (Entra ID join)
- [ ] Moved to the correct OU (`Computers\Workstations`)
- [ ] Group Policy applied: `gpresult /r` shows the expected GPOs
- [ ] Local admin account renamed or disabled, LAPS in place if used

## 4. Security

- [ ] Microsoft Defender on, signatures current: `Get-MpComputerStatus`
- [ ] Firewall on for all profiles: `Get-NetFirewallProfile`
- [ ] BitLocker enabled and recovery key stored in AD / Entra ID
- [ ] No leftover test accounts or setup files

## 5. Software

- [ ] Standard apps installed: Microsoft 365 Apps, Teams, browser, PDF reader, VPN client
- [ ] Department apps installed (per the request ticket)
- [ ] Printers for the user's location added

## 6. User handover

- [ ] User signs in successfully; profile, OneDrive and email open
- [ ] Network drives mapped; access to department share tested
- [ ] MFA / Authenticator set up with the user
- [ ] User shown: how to lock the screen, where to get help, how to raise a ticket
- [ ] Old device collected and wiped (if replacing)
- [ ] Ticket updated and closed with a short, friendly summary to the user

## Handover message template

> Hi [Name], your new laptop **[NW-WS-###]** is ready. You can sign in with your usual username and password.
> Your files, email and the **[Department]** drive are all set up. If anything doesn't work as expected,
> reply to this ticket or call the IT Service Desk on [number]. We're happy to help.
