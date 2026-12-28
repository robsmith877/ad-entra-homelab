# export-ca-policies.ps1
# Lab 5: saves each Conditional Access policy as JSON (a backup you can compare later) and prints a summary.
# Needs scope Policy.Read.All (step 8.2).
$out = "C:\Scripts\Lab5\ca-policies"
New-Item -ItemType Directory -Path $out -Force | Out-Null

Get-MgIdentityConditionalAccessPolicy -All | ForEach-Object {
    $file = Join-Path $out (($_.DisplayName -replace '[^\w\- ]', '') + ".json")
    $_ | ConvertTo-Json -Depth 10 | Set-Content -Path $file -Encoding UTF8
    [pscustomobject]@{ Policy = $_.DisplayName; State = $_.State; File = Split-Path $file -Leaf }
} | Format-Table -AutoSize