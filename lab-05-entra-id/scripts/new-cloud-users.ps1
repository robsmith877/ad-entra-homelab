# new-cloud-users.ps1
# Lab 5: creates cloud-only users from a CSV and adds them to SG-Licensed-Staff.
# Run after Connect-MgGraph (step 8.2). Temporary passwords print once; never save them to GitHub.
param(
    [Parameter(Mandatory)][string]$Domain,          # e.g. labhealth5.onmicrosoft.com
    [string]$CsvPath = "C:\Scripts\Lab5\new-hires.csv",
    [string]$LicenseGroup = "SG-Licensed-Staff"
)

$group = Get-MgGroup -Filter "displayName eq '$LicenseGroup'"
if (-not $group) { throw "Group $LicenseGroup not found" }

foreach ($row in Import-Csv $CsvPath) {
    $alias = ("{0}.{1}" -f $row.FirstName, $row.LastName).ToLower()
    $upn   = "$alias@$Domain"

    if (Get-MgUser -Filter "userPrincipalName eq '$upn'") {
        Write-Host "SKIP    $upn already exists" -ForegroundColor Yellow
        continue
    }

    $temp = "Lab5-" + (Get-Random -Minimum 100000 -Maximum 999999) + "!"
    $user = New-MgUser -AccountEnabled `
        -DisplayName "$($row.FirstName) $($row.LastName)" `
        -GivenName $row.FirstName -Surname $row.LastName `
        -UserPrincipalName $upn -MailNickname $alias `
        -Department $row.Department -JobTitle $row.JobTitle `
        -UsageLocation "US" `
        -PasswordProfile @{ Password = $temp; ForceChangePasswordNextSignIn = $true }

    # Joining the group gives them a license (Part 3)
    New-MgGroupMember -GroupId $group.Id -DirectoryObjectId $user.Id
    Write-Host ("CREATED {0,-40} {1,-10} temp password: {2}" -f $upn, $row.Department, $temp) -ForegroundColor Green
}