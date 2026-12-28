# offboard-cloud-user.ps1
# Lab 5: offboards a cloud user in the order an IAM team would: block sign-in, revoke sessions,
# mark as a leaver, remove group memberships (and with them group licenses and app access),
# remove direct licenses, and log what was done.
# Needs scopes User.ReadWrite.All, GroupMember.ReadWrite.All (step 8.2).
param(
    [Parameter(Mandatory)][string]$UserPrincipalName,
    [Parameter(Mandatory)][string]$Ticket
)

$u = Get-MgUser -UserId $UserPrincipalName -Property "id,displayName,accountEnabled"
$log = New-Object System.Collections.Generic.List[string]

# 1. Block sign-in first, so no new tokens can be issued
Update-MgUser -UserId $u.Id -AccountEnabled:$false
$log.Add("Blocked sign-in")

# 2. Revoke refresh tokens and session cookies already issued
Revoke-MgUserSignInSession -UserId $u.Id | Out-Null
$log.Add("Revoked sign-in sessions")

# 3. Mark as a leaver so attribute-based (dynamic) groups drop the account
Update-MgUser -UserId $u.Id -Department "Terminated"
$log.Add("Department set to Terminated")

# 4. Remove from assigned groups; dynamic groups update on their own after step 3
$groups = Get-MgUserMemberOf -UserId $u.Id -All |
    Where-Object { $_.AdditionalProperties.'@odata.type' -eq '#microsoft.graph.group' }
foreach ($g in $groups) {
    $grp = Get-MgGroup -GroupId $g.Id -Property "id,displayName,groupTypes"
    if ($grp.GroupTypes -contains 'DynamicMembership') {
        $log.Add("Dynamic group $($grp.DisplayName) will drop the account automatically")
        continue
    }
    Remove-MgGroupMemberDirectoryObjectByRef -GroupId $grp.Id -DirectoryObjectId $u.Id
    $log.Add("Removed from $($grp.DisplayName)")
}

# 5. Remove licenses assigned directly (group licenses leave with the group)
$states = (Get-MgUser -UserId $u.Id -Property licenseAssignmentStates).LicenseAssignmentStates
$direct = @($states | Where-Object { -not $_.AssignedByGroup } | ForEach-Object { $_.SkuId } | Select-Object -Unique)
if ($direct.Count -gt 0) {
    Set-MgUserLicense -UserId $u.Id -AddLicenses @() -RemoveLicenses $direct | Out-Null
    $log.Add("Removed $($direct.Count) direct license(s)")
}

# 6. Record it
$entry = "{0:yyyy-MM-dd HH:mm} | {1} | {2} | {3}" -f (Get-Date), $Ticket, $UserPrincipalName, ($log -join '; ')
Add-Content -Path "C:\Scripts\Lab5\offboarding-log.txt" -Value $entry
Write-Host "Offboarded $($u.DisplayName) for $Ticket" -ForegroundColor Cyan
$log | ForEach-Object { Write-Host "  $_" -ForegroundColor Green }