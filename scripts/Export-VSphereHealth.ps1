[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Server,
    [Parameter(Mandatory)][pscredential]$Credential,
    [ValidateRange(1,99)][double]$WarningFreePct = 20,
    [ValidateRange(1,99)][double]$CriticalFreePct = 10,
    [ValidateRange(1,3650)][int]$SnapshotAgeDays = 3,
    [ValidateRange(1,99)][double]$MaxUtilizationPct = 80,
    [string]$OutputRoot = (Join-Path $PSScriptRoot '../reports/health')
)
$ErrorActionPreference = 'Stop'
if ($CriticalFreePct -ge $WarningFreePct) { throw 'Critical threshold must be lower than warning threshold.' }
Import-Module VMware.VimAutomation.Core -ErrorAction Stop
Import-Module (Join-Path $PSScriptRoot '../modules/VMwareReporting.psm1') -Force
$connection = $null
try {
    $connection = Connect-VIServer -Server $Server -Credential $Credential -NotDefault -ErrorAction Stop
    $dir = New-ReportDirectory -Root $OutputRoot
    $now = Get-Date
    $datastores = @(Get-Datastore -Server $connection | ForEach-Object {
        Get-DatastoreAssessment -Name $_.Name -CapacityGB $_.CapacityGB -FreeGB $_.FreeSpaceGB -WarningFreePct $WarningFreePct -CriticalFreePct $CriticalFreePct
    })
    $vms = @(Get-VM -Server $connection)
    $snapshots = @(if ($vms.Count -gt 0) {
        Get-Snapshot -VM $vms -Server $connection | ForEach-Object {
            # Size can be unavailable with restricted privileges.
            $size = if ($null -ne $_.SizeGB) { [double]$_.SizeGB } else { $null }
            Get-SnapshotAssessment -VMName $_.VM.Name -Name $_.Name -Created $_.Created -Now $now -MaxAgeDays $SnapshotAgeDays -SizeGB $size
        }
    })
    $clusters = @(Get-Cluster -Server $connection | ForEach-Object {
        $cluster = $_
        $hosts = @(Get-VMHost -Location $cluster -Server $connection)
        $row = Get-ClusterCapacityAssessment -ClusterName $cluster.Name -Hosts $hosts -MaxUtilizationPct $MaxUtilizationPct
        $row | Add-Member -NotePropertyName HAEnabled -NotePropertyValue $cluster.HAEnabled
        $row | Add-Member -NotePropertyName DrsEnabled -NotePropertyValue $cluster.DrsEnabled
        $row
    })
    $hostHealth = @(Get-VMHost -Server $connection | ForEach-Object {
        [pscustomobject]@{
            Name = $_.Name; ConnectionState = [string]$_.ConnectionState; PowerState = [string]$_.PowerState
            Status = if ($_.ConnectionState -eq 'Connected' -and $_.PowerState -eq 'PoweredOn') { 'OK' } else { 'REVIEW' }
        }
    })
    Export-ReportCsv -Rows $datastores -Columns Name,CapacityGB,FreeGB,FreePct,Status -Path (Join-Path $dir 'datastores.csv')
    Export-ReportCsv -Rows $snapshots -Columns VMName,Name,Created,AgeDays,SizeGB,Status -Path (Join-Path $dir 'snapshots.csv')
    Export-ReportCsv -Rows $clusters -Columns ClusterName,EligibleHosts,TotalHosts,NPlusOneCpuPct,NPlusOneMemoryPct,Status,HAEnabled,DrsEnabled -Path (Join-Path $dir 'clusters.csv')
    Export-ReportCsv -Rows $hostHealth -Columns Name,ConnectionState,PowerState,Status -Path (Join-Path $dir 'hosts.csv')
    [pscustomobject]@{
        CollectedUtc = [datetime]::UtcNow.ToString('o')
        DatastoreAlerts = @($datastores | Where-Object Status -ne 'OK').Count
        SnapshotAlerts = @($snapshots | Where-Object Status -ne 'OK').Count
        ClusterAlerts = @($clusters | Where-Object { $_.Status -ne 'OK' -or -not $_.HAEnabled -or -not $_.DrsEnabled }).Count
        HostAlerts = @($hostHealth | Where-Object Status -ne 'OK').Count
        WarningFreePct = $WarningFreePct; CriticalFreePct = $CriticalFreePct
        SnapshotAgeDays = $SnapshotAgeDays; MaxUtilizationPct = $MaxUtilizationPct
    } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dir 'summary.json') -Encoding utf8
    Write-Output $dir
}
finally {
    if ($connection) { Disconnect-VIServer -Server $connection -Confirm:$false -ErrorAction Continue }
}
