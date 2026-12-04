# Checks that the Northshore IT support details show in Settings > System > About.
# Exit 0 = everything is set. Exit 1 = something is missing or wrong, so Intune runs the fix script.

$path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation'
$expected = @{
    Manufacturer = 'Northshore Health IT'
    SupportPhone = '604-555-0100'
    SupportHours = 'Mon-Fri 8am-5pm'
    SupportURL   = 'https://portal.manage.microsoft.com'
}

$wrong = foreach ($name in $expected.Keys) {
    $value = (Get-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue).$name
    if ($value -ne $expected[$name]) { $name }
}

if ($wrong) {
    Write-Output "Missing or wrong: $($wrong -join ', ')"
    exit 1
}

Write-Output 'Support details are set'
exit 0
