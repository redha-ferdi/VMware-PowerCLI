[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Server,
    [Parameter(Mandatory)][pscredential]$Credential,
    [string]$OutputRoot = (Join-Path $PSScriptRoot '../reports/inventory')
)
$ErrorActionPreference = 'Stop'
Import-Module VMware.VimAutomation.Core -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../modules/VMwareReporting.psm1') -Force
$connection = $null
try {
    $connection = Connect-VIServer -Server $Server -Credential $Credential -NotDefault -ErrorAction Stop
    $dir = New-ReportDirectory -Root $OutputRoot
    $vms = @(Get-VM -Server $connection | ForEach-Object {
        [pscustomobject]@{
            Name = $_.Name; Id = $_.Id; PowerState = [string]$_.PowerState
            NumCpu = $_.NumCpu; MemoryGB = $_.MemoryGB
            VMHost = if ($_.VMHost) { $_.VMHost.Name } else { '' }
            ProvisionedSpaceGB = $_.ProvisionedSpaceGB; UsedSpaceGB = $_.UsedSpaceGB
        }
    })
    $hosts = @(Get-VMHost -Server $connection | Select-Object Name,Version,Build,ConnectionState,PowerState,NumCpu,CpuTotalMhz,CpuUsageMhz,MemoryTotalGB,MemoryUsageGB)
    $clusters = @(Get-Cluster -Server $connection | Select-Object Name,HAEnabled,DrsEnabled)
    Export-ReportCsv -Rows $vms -Columns Name,Id,PowerState,NumCpu,MemoryGB,VMHost,ProvisionedSpaceGB,UsedSpaceGB -Path (Join-Path $dir 'vms.csv')
    Export-ReportCsv -Rows $hosts -Columns Name,Version,Build,ConnectionState,PowerState,NumCpu,CpuTotalMhz,CpuUsageMhz,MemoryTotalGB,MemoryUsageGB -Path (Join-Path $dir 'hosts.csv')
    Export-ReportCsv -Rows $clusters -Columns Name,HAEnabled,DrsEnabled -Path (Join-Path $dir 'clusters.csv')
    [pscustomobject]@{ ReportDirectory = $dir; VMCount = $vms.Count; HostCount = $hosts.Count; ClusterCount = $clusters.Count; CollectedUtc = [datetime]::UtcNow.ToString('o') } |
        ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dir 'summary.json') -Encoding utf8
    Write-Output $dir
}
finally {
    if ($connection) { Disconnect-VIServer -Server $connection -Confirm:$false -ErrorAction Continue }
}
