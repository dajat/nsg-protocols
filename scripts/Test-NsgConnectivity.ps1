[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$LinuxPrivateIp,

    [ValidateSet("Allow", "Deny")]
    [string]$ExpectedIcmp = "Allow",

    [string]$DnsName,

    [int]$SshPort = 22,

    [string]$WindowsPrivateIp
)

$ErrorActionPreference = "Stop"
$results = @()

$icmpReachable = Test-Connection -ComputerName $LinuxPrivateIp -Count 2 -Quiet -ErrorAction SilentlyContinue
$icmpPassed = if ($ExpectedIcmp -eq "Allow") { $icmpReachable } else { -not $icmpReachable }
$icmpResult = if ($icmpReachable) { "Replies received" } else { "No reply" }

$results += [PSCustomObject]@{
    Test     = "ICMP to Linux"
    Expected = $ExpectedIcmp
    Result   = $icmpResult
    Passed   = [bool]$icmpPassed
}

$sshReachable = Test-NetConnection -ComputerName $LinuxPrivateIp -Port $SshPort -InformationLevel Quiet -WarningAction SilentlyContinue
$sshResult = if ($sshReachable) { "Reachable" } else { "Not reachable" }
$results += [PSCustomObject]@{
    Test     = "SSH TCP $SshPort"
    Expected = "Reachable"
    Result   = $sshResult
    Passed   = [bool]$sshReachable
}

if ($DnsName) {
    $dnsRecords = Resolve-DnsName -Name $DnsName -ErrorAction SilentlyContinue
    $dnsPassed = $null -ne $dnsRecords
    $dnsResult = if ($dnsPassed) { "Resolved" } else { "Not resolved" }
    $results += [PSCustomObject]@{
        Test     = "DNS lookup"
        Expected = "Resolved"
        Result   = $dnsResult
        Passed   = [bool]$dnsPassed
    }
}

if ($WindowsPrivateIp) {
    $rdpReachable = Test-NetConnection -ComputerName $WindowsPrivateIp -Port 3389 -InformationLevel Quiet -WarningAction SilentlyContinue
    $rdpResult = if ($rdpReachable) { "Reachable" } else { "Not reachable" }
    $results += [PSCustomObject]@{
        Test     = "RDP TCP 3389"
        Expected = "Reachable"
        Result   = $rdpResult
        Passed   = [bool]$rdpReachable
    }
}

$results | Format-Table -AutoSize

$failed = @($results | Where-Object { -not $_.Passed })
if ($failed.Count -gt 0) {
    Write-Error "$($failed.Count) connectivity check(s) failed."
    exit 1
}

Write-Host "All requested connectivity checks passed."
