$ErrorActionPreference = 'Stop'
Import-Module (Join-Path $PSScriptRoot '../modules/VMwareReporting.psm1') -Force
$script:passed = 0
function Assert-Equal($Actual, $Expected, $Label) {
    if ($Actual -ne $Expected) { throw "$Label : expected [$Expected], got [$Actual]" }
    $script:passed++
    Write-Host "PASS $Label"
}
Assert-Equal (Get-DatastoreAssessment -Name ds -CapacityGB 100 -FreeGB 30).Status 'OK' 'Datastore OK'
Assert-Equal (Get-DatastoreAssessment -Name ds -CapacityGB 100 -FreeGB 20).Status 'WARNING' 'Warning boundary'
Assert-Equal (Get-DatastoreAssessment -Name ds -CapacityGB 100 -FreeGB 10).Status 'CRITICAL' 'Critical boundary'
Assert-Equal (Get-DatastoreAssessment -Name ds -CapacityGB 0 -FreeGB 0).Status 'UNKNOWN' 'Invalid capacity'
$now = [datetime]'2026-01-15T12:00:00'
Assert-Equal (Get-SnapshotAssessment -VMName vm -Name snap -Created ($now.AddDays(-3)) -Now $now).Status 'REVIEW' 'Snapshot boundary'
Assert-Equal (Get-SnapshotAssessment -VMName vm -Name snap -Created ($now.AddDays(1)) -Now $now).Status 'UNKNOWN' 'Future timestamp'
$data = Get-Content (Join-Path $PSScriptRoot '../examples/demo.json') -Raw | ConvertFrom-Json
$r = Get-ClusterCapacityAssessment -ClusterName demo -Hosts $data.hosts
Assert-Equal $r.Status 'OK' 'N+1 sample'
Assert-Equal $r.NPlusOneMemoryPct 70.31 'N+1 memory calculation'
Assert-Equal (Get-ClusterCapacityAssessment -ClusterName demo -Hosts @($data.hosts[0])).Status 'CRITICAL' 'Single host'
Assert-Equal (Get-ClusterCapacityAssessment -ClusterName demo -Hosts @()).Status 'UNKNOWN' 'No hosts'
$temp = Join-Path ([System.IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString() + '.csv')
try {
    Export-ReportCsv -Rows @([pscustomobject]@{ Name = '=1+1'; FreeGB = 12 }) -Columns Name,FreeGB -Path $temp
    Assert-Equal (Import-Csv $temp).Name "'=1+1" 'CSV formula neutralization'
    Export-ReportCsv -Rows @() -Columns Name,FreeGB -Path $temp
    Assert-Equal ((Get-Content $temp -Raw).Trim()) '"Name","FreeGB"' 'Empty CSV headers'
}
finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
}
Write-Host "$script:passed assertions passed."
