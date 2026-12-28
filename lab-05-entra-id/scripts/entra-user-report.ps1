# entra-user-report.ps1
# Lab 5: lists every user with department, status, license source, groups and last sign-in.
# Needs scopes User.Read.All, GroupMember.Read.All, AuditLog.Read.All (step 8.2).
$props = "id,displayName,userPrincipalName,department,jobTitle,accountEnabled,licenseAssignmentStates,signInActivity"
$users = Get-MgUser -All -Property $props

$report = foreach ($u in $users) {
    $groups = Get-MgUserMemberOf -UserId $u.Id -All |
        Where-Object { $_.AdditionalProperties.'@odata.type' -eq '#microsoft.graph.group' } |
        ForEach-Object { $_.AdditionalProperties.displayName }

    $licenseFrom = if (-not $u.LicenseAssignmentStates) { "None" }
                   elseif ($u.LicenseAssignmentStates | Where-Object { $_.AssignedByGroup }) { "Group" }
                   else { "Direct" }

    [pscustomobject]@{
        Name       = $u.DisplayName
        UPN        = $u.UserPrincipalName
        Department = $u.Department
        Enabled    = $u.AccountEnabled
        License    = $licenseFrom
        Groups     = ($groups | Sort-Object) -join '; '
        LastSignIn = $u.SignInActivity.LastSignInDateTime
    }
}

$report | Sort-Object Department, Name | Format-Table Name, Department, Enabled, License, LastSignIn -AutoSize
$report | Export-Csv "C:\Scripts\Lab5\entra-user-report.csv" -NoTypeInformation
Write-Host "Saved C:\Scripts\Lab5\entra-user-report.csv"