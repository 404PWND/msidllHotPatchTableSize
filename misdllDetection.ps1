$path = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"

$value = Get-ItemPropertyValue -Path $path `
    -Name HotPatchTableSize -ErrorAction SilentlyContinue

if ($null -eq $value) {
    Write-Output "Registry value missing - investigate"
    exit 0
}

if ($value -lt 8192) {
    Write-Output "HotPatchTableSize requires remediation"
    exit 1
}

Write-Output "Registry value compliant"
exit 0