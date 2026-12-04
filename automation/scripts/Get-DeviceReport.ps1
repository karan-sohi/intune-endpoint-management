#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.DeviceManagement

# Exports all Intune managed devices to a CSV and lists the ones that need attention.

param(
    [int]$StaleDays = 7,
    [string]$OutputPath = "./DeviceReport-$(Get-Date -Format 'yyyy-MM-dd').csv"
)

Connect-MgGraph -Scopes 'DeviceManagementManagedDevices.Read.All' -NoWelcome

$devices = Get-MgDeviceManagementManagedDevice -All

if (-not $devices) {
    Write-Host 'No managed devices found.'
    Disconnect-MgGraph | Out-Null
    return
}

$staleDate = (Get-Date).AddDays(-$StaleDays)

$report = foreach ($d in $devices) {
    [PSCustomObject]@{
        DeviceName   = $d.DeviceName
        User         = $d.UserPrincipalName
        OS           = $d.OperatingSystem
        OSVersion    = $d.OsVersion
        Ownership    = $d.ManagedDeviceOwnerType
        Compliance   = $d.ComplianceState
        Encrypted    = $d.IsEncrypted
        LastSync     = $d.LastSyncDateTime
        Stale        = $d.LastSyncDateTime -lt $staleDate
        SerialNumber = $d.SerialNumber
        Model        = $d.Model
    }
}

$report | Sort-Object DeviceName | Export-Csv -Path $OutputPath
Write-Host "Saved $($report.Count) device(s) to $OutputPath"

$report | Format-Table DeviceName, User, OS, Compliance, Encrypted, LastSync -AutoSize

$problems = $report | Where-Object { $_.Compliance -ne 'compliant' -or -not $_.Encrypted -or $_.Stale }

if ($problems) {
    Write-Host "Devices that need attention:" -ForegroundColor Yellow
    foreach ($p in $problems) {
        $reasons = @()
        if ($p.Compliance -ne 'compliant') { $reasons += "compliance: $($p.Compliance)" }
        if (-not $p.Encrypted)             { $reasons += 'not encrypted' }
        if ($p.Stale)                      { $reasons += "no check-in for over $StaleDays days" }
        Write-Host "  $($p.DeviceName): $($reasons -join ', ')"
    }
}
else {
    Write-Host 'All devices are compliant, encrypted and checked in recently.' -ForegroundColor Green
}

Disconnect-MgGraph | Out-Null
