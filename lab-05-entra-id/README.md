# Lab 5 - Microsoft Entra ID Administration

## Goal
Run identity for a small hospital ("Lab Health") in Microsoft Entra ID the way an IAM team would: users and groups, licensing, least-privilege and just-in-time admin access, MFA and passwordless sign-in, Conditional Access, risk-based protection, single sign-on, guest access, access governance and app identities.

## Environment
- Microsoft Entra tenant from the Microsoft Intune free trial, upgraded with a 30-day **Microsoft Entra ID P2** trial
- Admin work in the Microsoft Entra admin center and Microsoft 365 admin center
- WIN11-01 (Windows 11, domain-joined to `lab.local`, running in UTM on an M3 MacBook Pro) for Microsoft Graph PowerShell
- DC01 (Windows Server 2025 Core) from Labs 1-4 as the domain controller and time source

## What I built
| Area | What I set up |
| --- | --- |
| Users and groups | 11 cloud users (5 bulk-created from CSV), 1 B2B guest, 4 assigned security groups and 1 dynamic group (`user.department -eq "Radiology"`) |
| Licensing | Group-based licensing: members of SG-Licensed-Staff get Entra ID P2 automatically |
| Privileged access | Break-glass account excluded from every Conditional Access policy; Helpdesk Administrator **eligible** through PIM with MFA, justification, approval and a 1-hour limit; an administrative unit (AU-Nursing) with a role scoped to it |
| Governance | Access review of SG-Nursing; access package with approval and 30-day expiry; terms of use with acceptance tracking |
| Authentication | Microsoft Authenticator with number matching, SSPR, Temporary Access Pass, passkeys, custom banned passwords, user reporting of suspicious MFA prompts |
| Conditional Access | CA001 MFA for admin roles, CA002 MFA for all users, CA003 location block for clinical staff, CA004 phishing-resistant MFA for Global Admins, CA005 terms of use for PACS, CA006 risky sign-ins, CA007 high-risk users |
| Apps | SAML SSO to a gallery test app ("PACS Web Viewer"); user consent off with an admin consent workflow; an app registration that signs in with a certificate for app-only Microsoft Graph access |

![Conditional Access policies](screenshots/41-ca-policies-all.png)
![Phishing-resistant MFA satisfied with a passkey](screenshots/33-ca004-passkey-signin.png)
![High-risk user in ID Protection](screenshots/43-inc5007-risky-user.png)
![App-only Graph report](screenshots/47-app-only-report.png)

## Tickets worked
See [tickets.md](tickets.md): a dynamic group attribute typo, a lost MFA device fixed with a Temporary Access Pass, an expired PIM activation, a Conditional Access block traced in the sign-in logs, contractor offboarding by script, an administrative unit scope question, and a suspicious sign-in investigated in ID Protection.

## Scripts
- [new-cloud-users.ps1](scripts/new-cloud-users.ps1) - bulk-creates users from CSV and licenses them through a group
- [entra-user-report.ps1](scripts/entra-user-report.ps1) - who has what: department, account status, license source, last sign-in
- [export-ca-policies.ps1](scripts/export-ca-policies.ps1) - exports Conditional Access policies as JSON
- [offboard-cloud-user.ps1](scripts/offboard-cloud-user.ps1) - blocks sign-in, revokes sessions, removes groups and licenses, logs the ticket
- [connect-app-only.ps1](scripts/connect-app-only.ps1) - connects as an app registration with a certificate for unattended reports

## Problems I hit
- **Tenant only had Entra ID Free** -> the Intune trial doesn't include P1/P2 -> activated the Entra ID P2 trial under Entra admin center > Billing > Trials, then assigned it with group-based licensing.
- **SSPR said "you haven't registered"** -> users with only Microsoft Authenticator showed as *SSPR Not Capable* in the User registration details report -> added an email method so they had a reset method SSPR accepts.
- **Offboarding script ran on after a bad username** -> it didn't stop when the user lookup failed, so every later step errored and it wrote a misleading log line -> added `$ErrorActionPreference = 'Stop'` and a check that exits with "Nothing was changed" if the user isn't found.
- **PIM "Expired assignments" was empty** -> that tab lists assignments past their end date, not activations that ran out -> found the proof in the audit log instead: *PIM activation completed* and *PIM activation expired* exactly one hour apart.
- **CA004 didn't show on my first test sign-in** -> I signed in less than a minute after switching it from Report-only to On -> waited a few minutes and signed in again in a fresh session; CA004 then showed Success with a passkey.
- **Access package never appeared in My Access** -> the policy only allowed Admin; *Users in your directory* wasn't checked. After fixing it the direct link still returned a permission error -> assigned the package as an admin (with approval) so the 30-day assignment could still be tested.
- **Terms of use didn't appear for the SAML app** -> the third-party SAML test site opened without starting a fresh Entra sign-in, so Conditional Access never ran -> confirmed CA005 applies with What If. Also noted: never type Entra credentials into a third-party site's own login form.
- **Certificate sign-in failed with AADSTS700027 ("key expired")** -> the key's start time was 2 hours in the future because DC01 and WIN11-01 clocks were 2 hours fast -> pointed DC01 at `time.windows.com` with `w32tm`, resynced WIN11-01 from the domain, created a new certificate and replaced it on the app.

## Findings
- **Tor sign-ins were not flagged as anonymous IP.** Alex's sign-ins through Tor exits in Germany, Sweden and the Netherlands (IPv6) showed *No risk events*. Detection depends on Microsoft's threat intelligence and isn't guaranteed. CA006 is a defense layer, not a guarantee, so MFA for all users (CA002) still matters.
- **User-reported MFA prompts raise user risk, not sign-in risk.** When Alex denied and reported a prompt he didn't start, he went to High in *Risky users* but nothing appeared in *Risky sign-ins*.
- **Passkey users remediate without a password change.** With *Require risk remediation*, Alex's passkey sign-in cleared his high risk; a password user would have been forced to change their password.
- **Sign-in log rows don't always show the error you expect.** A blocked sign-in showed error 50133 (stale browser session) on its newest row, but the Conditional Access tab still showed CA003 blocking it. Always check the Conditional Access tab, not just the error code.

## What I learned
- Entra ID is identity for the cloud: no OUs or Group Policy. Access is built from groups, roles, Conditional Access and app assignments, and it often follows user attributes like department.
- Conditional Access policies start in report-only, are tested with What If, and always exclude a break-glass account so a mistake can't lock everyone out.
- Eligible admin roles in PIM beat permanent ones: access exists only when someone asks for it, with a reason, for a limited time, and it leaves an audit trail.
- Admins should use phishing-resistant MFA (passkeys), and every policy change needs a few minutes before you test it.
- Access should come from attributes, groups and access packages with expiry dates, not one-off assignments that nobody remembers to remove.
- Scripts that run unattended should sign in as an app with a certificate and only the permissions they need, not as an admin. Least privilege applies to apps too: my reporting app could read users but couldn't delete one.
- When authentication fails in strange ways, check the clock. Certificates, tokens and Kerberos all depend on correct time.
