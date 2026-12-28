[top-level-README.md](https://github.com/user-attachments/files/36944236/top-level-README.md)

# Windows, Active Directory & Microsoft Entra ID Home Lab

Hands-on labs built to practice desktop support and identity administration, on-premises and in the cloud: Active Directory, DNS, Group Policy, Windows 11, Microsoft Entra ID and Microsoft Graph PowerShell.

Built on a MacBook Pro (Apple M3 Pro) using UTM, with Windows Server 2025 Server Core managed entirely through SConfig and PowerShell. Lab 5 adds a Microsoft Entra tenant (Entra ID P2 trial) managed from the Entra admin center and Microsoft Graph PowerShell on the domain-joined Windows 11 client.

| Lab | Topic | Status |
| --- | --- | --- |
| [1](lab-01-domain-controller) | Domain controller (AD DS, DNS, OUs) on Server Core | Complete |
| [2](lab-02-domain-join) | Join Windows 11 to the domain | Complete |
| [3](lab-03-helpdesk-tickets) | Help desk ticket drills in AD | Complete |
| [4](lab-04-group-policy) | Group Policy and file shares | Complete |
| [5](lab-05-entra-id) | Microsoft Entra ID administration: Conditional Access, PIM, ID Protection, SSO, access governance and Microsoft Graph | Complete |

## Skills covered
- **On-premises identity:** AD DS, DNS, OUs, users and groups, domain join, Group Policy, NTFS and share permissions, help desk tickets
- **Cloud identity:** Entra ID users and groups, dynamic groups, group-based licensing, MFA, SSPR, passkeys, Conditional Access, Privileged Identity Management, administrative units, ID Protection, B2B guests, access reviews, access packages, SAML SSO, app consent and app registrations
- **Automation:** PowerShell and Microsoft Graph PowerShell for bulk user creation, reporting, policy export and offboarding, including app-only access with a certificate
- **Troubleshooting:** each lab includes simulated help desk and IAM tickets written up with the investigation, root cause, fix and prevention
