# connect-app-only.ps1
# Lab 5: connects to Microsoft Graph as the Lab5-Access-Report app with a certificate (no user, no MFA prompt).
# The app can only do what its granted application permissions allow.
param(
    [Parameter(Mandatory)][string]$ClientId,
    [Parameter(Mandatory)][string]$TenantId,
    [Parameter(Mandatory)][string]$Thumbprint
)
$MaximumFunctionCount = 32768
Disconnect-MgGraph -ErrorAction SilentlyContinue | Out-Null
Connect-MgGraph -ClientId $ClientId -TenantId $TenantId -CertificateThumbprint $Thumbprint -NoWelcome
Get-MgContext | Select-Object AppName, AuthType, Scopes