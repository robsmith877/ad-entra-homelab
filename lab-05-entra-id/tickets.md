# Lab 5 - Microsoft Entra ID Tickets

Simulated service desk tickets worked in the Lab Health Entra ID tenant. Each ticket was broken on purpose, reproduced as the affected user, troubleshot from the admin side, fixed and documented. Screenshot numbers refer to the `screenshots/` folder.

---

### INC-5001 - New hire missing PACS Web Viewer in My Apps (Grace Kim)
- **Reported:** New Radiology hire has no PACS Web Viewer tile in My Apps; coworkers do.
- **Verification:** Employment and department confirmed with Radiology manager (simulated).
- **Investigation:** PACS Web Viewer is assigned to dynamic group SG-Dyn-Radiology (rule: `user.department -eq "Radiology"`), not to individual users. User was in SG-Licensed-Staff but not SG-Dyn-Radiology. Dynamic membership rules > Validate Rules showed "Does not match": department attribute was "Radiolgy". (Screenshot 24)
- **Root cause:** HR typo in the department attribute kept the user out of the attribute-based group that grants the app.
- **Resolution:** Corrected department to "Radiology". User rejoined SG-Dyn-Radiology within minutes; tile appeared in My Apps and SSO sign-in worked.
- **Prevention:** Asked HR to pick departments from a fixed list; added a dynamic-group membership check to the new-hire verification steps.

### INC-5002 - Lost MFA device, can't approve sign-ins (Maria Lopez)
- **Reported:** User replaced her phone and can no longer approve Microsoft Authenticator prompts.
- **Verification:** Identity confirmed by calling back the 4 West desk number on file and confirming with her charge nurse (simulated) before any change was made.
- **Investigation:** Users > Maria Lopez > Authentication methods showed Authenticator registered to the old device as her only app-based MFA method.
- **Root cause:** Her MFA method was tied to a device she no longer has.
- **Resolution:** Deleted the old Authenticator method and revoked her sessions. Issued a one-time Temporary Access Pass (1-hour lifetime, enforced by the TAP policy). User signed in at mysignins.microsoft.com/security-info with the TAP and registered Authenticator on the new phone. Sign-in with MFA approval confirmed. (Screenshot 25, pass blurred)
- **Prevention:** Encourage users to register a second method. Grant the service desk Authentication Administrator for this task rather than Global Administrator.

### INC-5003 - Password reset denied for help desk admin (Alex Rivera)
- **Reported:** IT user who reset passwords the day before now can't reset anyone's password.
- **Verification:** Confirmed the caller is the IT staff member assigned the Helpdesk Administrator role through PIM.
- **Investigation:** As Alex, Users > Priya Shah > Reset password opened a pane stating "The password can not be reset. This may be due to an incorrect level of administrative privilege." PIM > Assignments showed Alex as Eligible, not Active. Audit logs (Service: PIM, last 7 days) showed "Add member to role completed (PIM activation)" at 4:16 PM on 12/21 and "Remove member from role (PIM activation expired)" at 5:16 PM, exactly the 1-hour maximum activation. A new activation request from 12/23 was still waiting for approval. (Screenshot 26)
- **Root cause:** Not a fault. Just-in-time role activation expired by design, and the new activation had not been approved yet.
- **Resolution:** Approved Alex's pending activation in PIM > Approve requests. After signing out and back in, Alex reset Priya's password successfully. Confirmed he still can't reset a Global Administrator's password, as expected for Helpdesk Administrator.
- **Prevention:** Role holders activate at the start of a shift. If approvers can't respond quickly, consider raising the maximum activation to match a shift (8 hours).

### INC-5004 - Clinical user blocked by Conditional Access in Houston (Maria Lopez)
- **Reported:** User at work in Houston sees "You cannot access this right now."
- **Verification:** Confirmed the user's location and that the issue started after a recent policy change (simulated).
- **Investigation:** Sign-in logs (filtered to user, Status: Failure) showed the failed attempt. That row's error code was 50133 (old browser session no longer valid), but its Conditional Access tab showed CA003 - Block clinical staff outside allowed countries as Failure/blocked. Named locations > Allowed countries had Canada checked and United States unchecked. (Screenshot 27)
- **Root cause:** A named location edit ("add Canada for a traveling nurse") unchecked United States, so CA003 blocked every clinical user signing in from the U.S.
- **Resolution:** Re-checked United States, removed Canada and saved. What If for the user with Country = United States showed only CA002 (MFA) applying and CA003 under "Policies that will not apply." User signed in after MFA.
- **Prevention:** Test named location and Conditional Access changes with What If before saving, and route them through change control.

### INC-5005 - Contractor offboarding (James Carter)
- **Reported:** Radiology manager reports contractor's last shift ended; access must be removed immediately.
- **Verification:** Request confirmed with the contractor's manager (simulated).
- **Investigation:** User still had an active browser session in My Apps with PACS Web Viewer open, group memberships (SG-Contractors, SG-Licensed-Staff, SG-Dyn-Radiology) and a group-assigned license.
- **Root cause:** Planned offboarding; no fault.
- **Resolution:** Ran `offboard-cloud-user.ps1` with Microsoft Graph PowerShell: blocked sign-in, revoked sign-in sessions, set department to "Terminated", removed assigned group memberships and direct licenses, and logged the action to `offboarding-log.txt`. A new sign-in attempt was refused with error 50057 (user account is disabled). Licenses were removed and the user dropped out of SG-Dyn-Radiology, removing PACS access. (Screenshots 28 and 29)
- **Script fix:** The first run used the wrong UPN domain. The script kept running after the user lookup failed and recorded a misleading log entry. Added `$ErrorActionPreference = 'Stop'` and a check that stops the script with "Nothing was changed" if the user isn't found. Removed the bad log line.
- **Prevention:** Disable first and delete later (deleted users can be restored for 30 days). Use the scripted, logged process for every leaver so no step is skipped.
