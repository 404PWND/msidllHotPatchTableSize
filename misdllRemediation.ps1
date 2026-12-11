$path = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"

$backup = "$env:ProgramData\HotPatchRegistryBackup.reg"

reg export "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" $backup /y

if ($LASTEXITCODE -ne 0) {
    Write-Output "Registry backup failed"
    exit 1
}

try {
    Set-ItemProperty -Path $path `
        -Name HotPatchTableSize `
        -Value 0x2000 -Type DWord -ErrorAction Stop

    Write-Output "Remediated - restart required"
    exit 0
}
catch {
    Write-Output $_.Exception.Message
    exit 1
}

