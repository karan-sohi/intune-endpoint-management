# Apps

This covers deploying a Store app as required, offering one as available in Company Portal, packaging and deploying a Win32 app, deploying Microsoft 365 Apps, and protecting work data on a personal iPhone. The Windows apps were tested on `NHC-LABWIN01` as Sarah Chen.

## Company Portal

Company Portal is a Microsoft Store app (new) set to Required for `GRP-Autopilot-Devices`, installed for the whole device (system context). It installed without Sarah doing anything and shows the Northshore branding, her device and "Can access company resources".

Screenshots: [app settings](screenshots/p4-A-company-portal-app.png), [installed](screenshots/p4-A-company-portal-installed.png), [Company Portal on the VM](screenshots/p4-A-company-portal-on-vm.png), [Start menu](screenshots/p4-A-start-menu-company-portal.png)

## Microsoft To Do

To Do is a Store app set to Available for `GRP-All-Staff`, installed per user and featured in Company Portal under Productivity. Available apps only work with user groups. Sarah installed it herself from Company Portal without admin rights.

Screenshots: [app settings](screenshots/p4-B-todo-available.png), [To Do in Company Portal](screenshots/p4-B-todo-in-company-portal.png), [installed](screenshots/p4-B-todo-installed.png)

## 7-Zip (Win32)

I packaged the 7-Zip installer `7z2606-x64.exe` on my host machine with the Microsoft Win32 Content Prep Tool (`IntuneWinAppUtil.exe`) and uploaded the `.intunewin` file.

- Install command: `7z2606-x64.exe /S`
- Uninstall command: `"C:\Program Files\7-Zip\Uninstall.exe" /S`
- System install, no restart, x64 only, Windows 10 22H2 or later
- Required for `GRP-Autopilot-Devices`

The Intune Management Extension showed a "Downloading and installing software" notification and 7-Zip opened on the VM a minute later, but Intune reported the app as Failed with "The application was not detected after installation completed successfully (0x87D1041C)".

In `C:\ProgramData\Microsoft\IntuneManagementExtension\Logs\AppWorkload.log` the install command ran fine, but detection was checking an MSI product code with the placeholder text "The product code is prefilled" (error 87). I had left an MSI detection rule on an EXE install. After changing it to a file rule (`C:\Program Files\7-Zip\7z.exe` exists), the app showed as Installed without reinstalling anything.

Screenshots: [requirements](screenshots/p4-C-7zip-requirements.png), [install notification](screenshots/p4-C-7zip-installing-toast.png), [7-Zip on the VM](screenshots/p4-C-7zip-on-vm.png), [failed](screenshots/p4-C-7zip-failed.png), [not detected error](screenshots/p4-C-7zip-not-detected-0x87D1041C.png), [log: install command](screenshots/p4-C-ime-log-install-command.png), [log: detection error](screenshots/p4-C-ime-log-detection-error.png), [installed after the fix](screenshots/p4-C-7zip-installed-after-fix.png)

## Microsoft 365 Apps

Microsoft 365 Apps for Windows is deployed with the configuration designer: Word, Excel, PowerPoint and Outlook, 64-bit, Monthly Enterprise Channel, older versions removed and the license terms accepted for users. It's Required for `GRP-Autopilot-Devices`.

All four apps installed on the VM, and Word signed Sarah in automatically. At the time Sarah had no Office license, so Word showed "Activation Required" and would have switched to reduced functionality after the grace period. She later got a Microsoft 365 E5 trial for [remediations](../automation/#remediation-support-details), which includes Office. The user status showed Installed before the device status caught up.

Screenshots: [install status](screenshots/p4-D-m365-apps-status.png), [Office apps on the VM](screenshots/p4-D-office-apps-start-menu.png), [Word account page](screenshots/p4-D-word-activation-required.png)

## App protection on iPhone

`APP - iOS clinic data protection` is an app protection policy for Edge, Word, Excel, Outlook and Teams on iOS, assigned to `GRP-All-Staff`. It protects work data inside the apps without enrolling the phone:

- No backup of work data to iCloud, and no saving copies outside OneDrive and SharePoint
- Work data can only be sent to and pasted into other managed apps
- Third-party keyboards blocked
- A numeric PIN of at least 4 digits with no simple patterns, Face ID allowed, checked again after 30 minutes
- Jailbroken devices blocked

I tested it with Edge on my own iPhone, using Authenticator as the broker. After Sarah's work account was added, Edge said the organization was protecting its data, asked for a PIN that didn't allow repeats or sequences, and blocked my custom keyboard. Text copied from the work profile couldn't be pasted into Notes. In Intune the report shows Sarah, Edge, iPhone and Unmanaged.

Opening Office 365 content in Edge on the phone hit the compliant-device policy (CA03), since the phone isn't enrolled. App protection and a compliant-device requirement solve different problems, so a real setup would use "Require app protection policy" for personal phones instead.

The selective wipe stayed pending until Edge checked in again. The next time I opened Edge it showed "Your organization has removed its data for this account" and removed Sarah's account, while my personal profile stayed.

Screenshots: [policy](screenshots/p4-E-app-protection-policy.png), [app protection status](screenshots/p4-E-app-protection-status.png), [protection message](screenshots/p4-E-iphone-protection-message.png), [keyboard blocked and PIN rules](screenshots/p4-E-iphone-keyboard-blocked.png), [work profile](screenshots/p4-E-iphone-myapps-work-profile.png), [paste blocked](screenshots/p4-E-iphone-paste-blocked.png), [blocked by CA03](screenshots/p4-E-iphone-ca03-blocked.png), [selective wipe](screenshots/p4-E-iphone-selective-wipe.png)
