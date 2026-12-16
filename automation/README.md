# Automation

Scripts and reporting: a Microsoft Graph device report, a remediation script pair, Endpoint analytics and the built-in Intune reports.

## Device report

[Get-DeviceReport.ps1](scripts/Get-DeviceReport.ps1) runs on my Mac in PowerShell 7. It pulls every Intune managed device and saves it to a CSV with the user, OS version, ownership, compliance, encryption, last sync, serial number and model. It then lists any device that is non-compliant, not encrypted or hasn't checked in for a set number of days (7 by default).

It only asks for `DeviceManagementManagedDevices.Read.All`, so it can read devices but can't change anything.

```powershell
./Get-DeviceReport.ps1
./Get-DeviceReport.ps1 -StaleDays 14 -OutputPath ./devices.csv
```

The first run picked up `NHC-LABWIN01` as compliant and encrypted. To check the warning part, I ran it with `-StaleDays 0`, and the device was flagged for no check-in. The CSV files are in `.gitignore` because they contain user data.

The first time it failed with "Get-MgDeviceManagementManagedDevice is not recognized". The Graph SDK is split into modules, and I only had the authentication one. `Install-Module` couldn't find the module because the PowerShell Gallery wasn't registered properly on my Mac, so I installed it with `Install-PSResource` instead:

```powershell
Install-PSResource Microsoft.Graph.Authentication, Microsoft.Graph.DeviceManagement -Scope CurrentUser -TrustRepository
```

I also added `#Requires -Modules` to the top of the script so it stops with a clear message if a module is missing.

Screenshots: [console output](screenshots/p5-A-device-report-console.png), [stale test](screenshots/p5-A-device-report-stale-test.png), [CSV](screenshots/p5-A-device-report-csv.png)

## Remediation: support details

Every clinic PC should show Northshore IT's support details in Settings > System > About. Those values live in `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation`, so I wrote a remediation pair for them:

- [Detect-SupportInfo.ps1](remediations/Detect-SupportInfo.ps1) checks Manufacturer, SupportPhone, SupportHours and SupportURL. It exits 0 if all four are right, or 1 and lists the ones that are missing or wrong.
- [Remediate-SupportInfo.ps1](remediations/Remediate-SupportInfo.ps1) writes the four values. Intune only runs it when detection exits 1.

The remediation `NHC - Support info` runs as SYSTEM in 64-bit PowerShell, with no signature check, every hour on `GRP-Autopilot-Devices` with the Clinical scope tag. 64-bit matters here, because a 32-bit process would write to the WOW6432Node copy of the key and Settings wouldn't show it.

Remediations need Windows Enterprise E3/E5 for the users. EMS E5 doesn't include that, so I started a Microsoft 365 E5 trial, assigned it to Sarah, and then turned on Windows license verification under Tenant administration > Connectors and tokens > Windows data. I also turned on the Windows diagnostic data setting on the same page for the update reports.

On the first run the detection script found all four values missing, the remediation set them and the check after it passed. To test it again I deleted SupportPhone in regedit on the VM. The phone number disappeared from Settings, and a few minutes later the remediation put it back.

The device status page in Intune only showed "Without issues", because the hourly run after the fix replaced the earlier result. The proof of the fix is in `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\HealthScripts.log`, which shows the detection output, the remediation output and the exit codes (first detect 1, remediation 0, last detect 0).

Screenshots: [Windows data settings](screenshots/p5-B-windows-data.png), [Sarah's licences](screenshots/p5-B-sarah-licences.png), [remediation settings](screenshots/p5-B-remediation-settings.png), [overview](screenshots/p5-B-remediation-overview.png), [SupportPhone deleted](screenshots/p5-B-regedit-supportphone-deleted.png), [phone missing in Settings](screenshots/p5-B-about-phone-missing.png), [phone restored](screenshots/p5-B-about-phone-restored.png), [log: detection](screenshots/p5-B-healthscripts-detection.png), [log: result sent to Intune](screenshots/p5-B-healthscripts-result.png)

## Endpoint analytics

Endpoint analytics was already connected in the tenant. The Intune data collection policy is a Windows health monitoring profile assigned to All Devices, and it's what lets devices send startup, app reliability and other health data to Intune. Configuration Manager data collection is not connected because there is no ConfigMgr in this lab.

The first data took about ten days to show up. While waiting I checked each part on the VM: the data collection profile had succeeded, the DiagTrack service was running, no policy limited diagnostic data, and `Test-NetConnection v10.events.data.microsoft.com -Port 443` succeeded. NHC-LABWIN01 then got a startup performance score of 74 (Meeting goals). The last sign-in wasn't counted because it came right after a feature update. The tenant score still shows insufficient data with only one device.

Screenshots: [settings](screenshots/p5-C-endpoint-analytics-settings.png), [data collection policy](screenshots/p5-C-data-collection-policy.png), [startup performance](screenshots/p5-C-startup-performance.png)

## Built-in reports

- Device compliance: NHC-LABWIN01 compliant, nothing in grace period or non-compliant
- Policy configuration status: all six policies (BitLocker, Defender, Firewall, LAPS, workstation baseline and Ring 1 - Pilot) succeeded with no errors or conflicts
- App install status: 7-Zip, Company Portal, Microsoft 365 Apps and To Do at 0% install failure
- Ring 1 - Pilot: all 19 settings succeeded on the device

I also exported the compliance report to CSV. It has the same kind of data as my Graph script, but the script is better for a scheduled export or a custom check.

Screenshots: [compliance](screenshots/p5-D-compliance-report.png), [policy configuration status](screenshots/p5-D-policy-configuration-status.png), [app install status](screenshots/p5-D-app-install-status.png), [7-Zip device status](screenshots/p5-D-7zip-device-status.png), [update ring](screenshots/p5-D-update-ring-status.png), [compliance export](screenshots/p5-D-compliance-export.png)
