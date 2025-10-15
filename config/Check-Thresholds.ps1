param(
  [string]$ResultsFile = "results\results.jtl",
  [double]$ThresholdP95 = 500,
  [double]$ThresholdErrorRate = 1.0,
  [double]$ThresholdThroughput = 30
)

$headers = @('timeStamp','elapsed','label','responseCode','responseMessage','threadName','dataType','success','bytes','grpThreads','allThreads','Latency','IdleTime','Connect')
if (-not (Test-Path $ResultsFile)) { Write-Error "No existe $ResultsFile"; exit 2 }

$firstLine = Get-Content $ResultsFile -TotalCount 1
if ($firstLine -notmatch 'timeStamp,') {
  $tmp = Join-Path (Split-Path $ResultsFile) "tmp_results.csv"
  @($headers -join ',') + (Get-Content $ResultsFile) | Set-Content $tmp -Encoding UTF8
  $fileToRead = $tmp
} else { $fileToRead = $ResultsFile }

$rows = Import-Csv $fileToRead
if (-not $rows) { Write-Host "P95: 0 ms | Error rate: 0% | Throughput: 0 RPS"; exit 1 }

$elapsed = $rows | ForEach-Object { [double]$_.'elapsed' }
$success = $rows | ForEach-Object { $_.'success' -eq 'true' }
$timestamps = $rows | ForEach-Object { [double]$_.'timeStamp' }

$sorted = $elapsed | Sort-Object
$idx = [math]::Floor(0.95 * $sorted.Count); if ($idx -ge $sorted.Count) { $idx = $sorted.Count - 1 }
$p95 = [math]::Round($sorted[$idx],0)

$total = $success.Count
$errors = ($success | Where-Object { -not $_ }).Count
$errorRate = if ($total -gt 0) { [math]::Round(100.0 * $errors / $total, 2) } else { 0.0 }

$minTs = ($timestamps | Measure-Object -Minimum).Minimum
$maxTs = ($timestamps | Measure-Object -Maximum).Maximum
$durationSec = if ($maxTs -gt $minTs) { ($maxTs - $minTs)/1000.0 } else { 1 }
$throughput = [math]::Round($total / $durationSec, 2)

Write-Host ("P95: {0} ms | Error rate: {1}% | Throughput: {2} RPS" -f $p95, $errorRate, $throughput)

$fail = $false
if ($p95 -gt $ThresholdP95) { Write-Host "FAIL: P95 ($p95 ms) > $ThresholdP95 ms"; $fail = $true }
if ($errorRate -gt $ThresholdErrorRate) { Write-Host "FAIL: Error rate ($errorRate%) > $ThresholdErrorRate%"; $fail = $true }
if ($throughput -lt $ThresholdThroughput) { Write-Host "FAIL: Throughput ($throughput RPS) < $ThresholdThroughput RPS"; $fail = $true }

if ($fail) { exit 1 } else { Write-Host "PASS: Todos los umbrales se cumplieron"; exit 0 }
