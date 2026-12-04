# Sets the Northshore IT support details shown in Settings > System > About.
# Runs only when Detect-SupportInfo.ps1 exits with 1.

$path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation'
$values = @{
    Manufacturer = 'Northshore Health IT'
    SupportPhone = '604-555-0100'
    SupportHours = 'Mon-Fri 8am-5pm'
    SupportURL   = 'https://portal.manage.microsoft.com'
}

try {
    if (-not (Test-Path $path)) {
        New-Item -Path $path -Force | Out-Null
    }
    foreach ($name in $values.Keys) {
        Set-ItemProperty -Path $path -Name $name -Value $values[$name] -Type String -Force
    }
    Write-Output 'Support details set'
    exit 0
}
catch {
    Write-Output "Failed: $($_.Exception.Message)"
    exit 1
}
