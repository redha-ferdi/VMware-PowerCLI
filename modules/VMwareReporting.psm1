Set-StrictMode -Version Latest

function Get-DatastoreAssessment {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][double]$CapacityGB,
        [Parameter(Mandatory)][double]$FreeGB,
        [ValidateRange(1,99)][double]$WarningFreePct = 20,
        [ValidateRange(1,99)][double]$CriticalFreePct = 10
    )
    if ($CriticalFreePct -ge $WarningFreePct) { throw 'Critical threshold must be lower than warning threshold.' }
    $status = 'UNKNOWN'
    $freePct = $null
    if ($CapacityGB -gt 0 -and $FreeGB -ge 0 -and $FreeGB -le $CapacityGB -and
        -not [double]::IsInfinity($CapacityGB) -and -not [double]::IsInfinity($FreeGB)) {
        $rawPct = $FreeGB / $CapacityGB * 100
        $freePct = [math]::Round($rawPct, 2)
        $status = if ($rawPct -le $CriticalFreePct) { 'CRITICAL' }
                  elseif ($rawPct -le $WarningFreePct) { 'WARNING' }
                  else { 'OK' }
    }
    [pscustomobject]@{
        Name = $Name; CapacityGB = $CapacityGB; FreeGB = $FreeGB
        FreePct = $freePct; Status = $status
    }
}

function Get-SnapshotAssessment {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$VMName,
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][datetime]$Created,
        [datetime]$Now = (Get-Date),
        [ValidateRange(1,3650)][int]$MaxAgeDays = 3,
        [Nullable[double]]$SizeGB
    )
    $age = ($Now - $Created).TotalDays
    $status = if ($age -lt 0) { 'UNKNOWN' }
              elseif ($age -ge $MaxAgeDays) { 'REVIEW' }
              else { 'OK' }
    [pscustomobject]@{
        VMName = $VMName; Name = $Name; Created = $Created.ToString('o')
        AgeDays = [math]::Round($age,2); SizeGB = $SizeGB; Status = $status
    }
}

function Get-ClusterCapacityAssessment {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$ClusterName,
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Hosts,
        [ValidateRange(1,99)][double]$MaxUtilizationPct = 80
    )
    # Only connected, powered-on hosts available for workload placement.
    $eligible = @($Hosts | Where-Object { $_.ConnectionState -eq 'Connected' -and $_.PowerState -eq 'PoweredOn' })
    $cpu = $null; $mem = $null
    $status = 'UNKNOWN'
    if ($eligible.Count -ge 2) {
        $valid = @($eligible | Where-Object {
            $null -ne $_.CpuTotalMhz -and $null -ne $_.CpuUsageMhz -and
            $null -ne $_.MemoryTotalGB -and $null -ne $_.MemoryUsageGB -and
            $_.CpuTotalMhz -gt 0 -and $_.MemoryTotalGB -gt 0 -and
            $_.CpuUsageMhz -ge 0 -and $_.MemoryUsageGB -ge 0 -and
            $_.CpuUsageMhz -le $_.CpuTotalMhz -and $_.MemoryUsageGB -le $_.MemoryTotalGB
        })
        if ($valid.Count -eq $eligible.Count) {
            # Conservatively subtract the largest host in each resource dimension.
            $cpuStats = $eligible | Measure-Object CpuTotalMhz -Sum -Maximum
            $memStats = $eligible | Measure-Object MemoryTotalGB -Sum -Maximum
            $survivingCpu = $cpuStats.Sum - $cpuStats.Maximum
            $survivingMem = $memStats.Sum - $memStats.Maximum
            $cpuRaw = 100 * ($eligible | Measure-Object CpuUsageMhz -Sum).Sum / $survivingCpu
            $memRaw = 100 * ($eligible | Measure-Object MemoryUsageGB -Sum).Sum / $survivingMem
            $cpu = [math]::Round($cpuRaw,2)
            $mem = [math]::Round($memRaw,2)
            $status = if ($cpuRaw -gt 100 -or $memRaw -gt 100) { 'CRITICAL' }
                      elseif ($cpuRaw -gt $MaxUtilizationPct -or $memRaw -gt $MaxUtilizationPct) { 'WARNING' }
                      else { 'OK' }
        }
    }
    elseif ($eligible.Count -eq 1) { $status = 'CRITICAL' }
    [pscustomobject]@{
        ClusterName = $ClusterName; EligibleHosts = $eligible.Count
        TotalHosts = $Hosts.Count; NPlusOneCpuPct = $cpu
        NPlusOneMemoryPct = $mem; Status = $status
    }
}

function New-ReportDirectory {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Root)
    $name = '{0}-{1}' -f (Get-Date -Format 'yyyyMMdd-HHmmss'),([guid]::NewGuid().ToString('N').Substring(0,8))
    $null = [System.IO.Directory]::CreateDirectory($Root)
    $path = Join-Path $Root $name
    New-Item -ItemType Directory -Path $path -ErrorAction Stop | Select-Object -ExpandProperty FullName
}

function Export-ReportCsv {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Rows,
        [Parameter(Mandatory)][string[]]$Columns,
        [Parameter(Mandatory)][string]$Path
    )
    if ($Rows.Count -eq 0) {
        ($Columns | ForEach-Object { '"' + $_.Replace('"','""') + '"' }) -join ',' | Set-Content -LiteralPath $Path -Encoding utf8
        return
    }
    # Neutralize spreadsheet formula prefixes on text fields; numeric values stay numeric.
    $safe = foreach ($row in $Rows) {
        $record = [ordered]@{}
        foreach ($column in $Columns) {
            $value = $row.$column
            if ($value -is [string] -and $value -match '^\s*[=+\-@]') { $value = "'" + $value }
            $record[$column] = $value
        }
        [pscustomobject]$record
    }
    $safe | Export-Csv -LiteralPath $Path -NoTypeInformation -Encoding utf8
}
Export-ModuleMember -Function Get-DatastoreAssessment,Get-SnapshotAssessment,Get-ClusterCapacityAssessment,New-ReportDirectory,Export-ReportCsv
