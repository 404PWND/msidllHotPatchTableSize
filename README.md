## Summary
Since the November hotpatch (KB5132043), some apps on hotpatched Windows 11 24H2+ devices (Windows Autopatch) fail to install, open, or run, with `ERROR_ALLOTTED_SPACE_EXCEEDED (0xC0000099)`. Microsoft has confirmed the issue. It is still listed as a known issue in the December hotpatch (KB5135659), and the fix is promised in a future Windows update.

We're deploying Microsoft's documented workaround as a temporary fix until then.

## Symptoms
- Apps fail to install or launch with no window, splash screen, or MSI log
- Error `0xC0000099` (ERROR_ALLOTTED_SPACE_EXCEEDED)
- Affects apps that load the 32-bit Windows Installer library (`msi.dll`): mostly 32-bit apps, sometimes 64-bit
- Known affected: Outlook, other Office apps, some third-party apps

## Cause
This is **not** a disk space problem. The hotpatch loader's internal lookup table fills up, and Windows ends the process before any UI or installer log appears. Devices on the standard (non-hotpatch) November security update are not expected to be affected.

## Workaround
`HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management`
- `HotPatchTableSize` (REG_DWORD) = `0x2000` (8192 decimal)
- Back up the registry first
- Restart required

## Scripts
- `misdllDetection.ps1`: flags devices where the value is below 8192 (exit 1). A missing value is reported for review, not remediated.
- `misdllRemediation.ps1`: backs up the key to `%ProgramData%\HotPatchRegistryBackup.reg`, then sets the value.

## Status
- [x] Scripts written and tested on multiple systems
- [x] Deployed via Intune/RMM to hotpatched Win11 24H2+ devices
- [x] Remediated devices restarted
- [x] Affected apps (Outlook/Office/etc.) verified working
- [ ] Microsoft fix released (KB: _TBD_)
- [ ] Microsoft fix deployed and verified
- [ ] Remediation assignment stopped
- [ ] Value rolled back/removed if Microsoft guidance calls for it

## Rollback
Run `reg import "%ProgramData%\HotPatchRegistryBackup.reg"` from an elevated prompt, then restart.

## References
- [KB5135659: December hotpatch, known issues and workaround (Microsoft)](https://support.microsoft.com/en-us/servicing/os/hotpatch/windows-11/2026/kb5135659-windows-11-24h2-25h2-26h2-security-update)
- [Microsoft confirms app installation/launch issues after hotpatch (BleepingComputer)](https://bleepingcomputer.com/news/microsoft/microsoft-confirms-app-installation-launch-issues-after-hotpatch)
- [KB5132043 causes software not to install with no error logs (urtech)](https://www.urtech.ca/2026/12/solved-windows-11-kb5132043-causes-software-not-to-install-with-no-splash-screen-or-error-logs/)
