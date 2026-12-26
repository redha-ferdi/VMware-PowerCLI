[CmdletBinding()]
param([string]$InputPath = (Join-Path $PSScriptRoot '../examples/demo.json'))
$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../modules/VMwareReporting.psm1') -Force
$data = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json
$ds = @($data.datastores | ForEach-Object {
    Get-DatastoreAssessment -Name $_.name -CapacityGB $_.capacityGB -FreeGB $_.freeGB
})
$snaps = @($data.snapshots | ForEach-Object {
    Get-SnapshotAssessment -VMName $_.vmName -Name $_.name -Created ([datetime]$_.created) -Now ([datetime]$data.now) -SizeGB $_.sizeGB
})
$cluster = Get-ClusterCapacityAssessment -ClusterName 'demo-cluster' -Hosts $data.hosts
[pscustomobject]@{ Datastores = $ds; Snapshots = $snaps; Cluster = $cluster } | ConvertTo-Json -Depth 6
