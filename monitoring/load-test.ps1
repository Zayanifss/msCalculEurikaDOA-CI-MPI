param(
    [string]$Gateway = "http://localhost:8181",
    [int]$Requests = 200,
    [int]$DelayMs = 100
)

$calc  = "$Gateway/calculatrice-service/api/calcul"
$stats = "$Gateway/calculstatistique-service/api/stats"

Write-Host "Smoke test..." -ForegroundColor Cyan
foreach ($url in @("$calc/test", "$calc/somme?a=2&b=3", "$stats/moyenne?a=10&b=20", "$calc/resultats")) {
    try {
        $r = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 10
        Write-Host ("  OK   {0}  {1}" -f $r.StatusCode, $url) -ForegroundColor Green
    } catch {
        Write-Host ("  FAIL {0}  {1}" -f $_.Exception.Message, $url) -ForegroundColor Red
    }
}

Write-Host "Sending $Requests requests (Ctrl+C to stop)..." -ForegroundColor Cyan
$ok = 0; $fail = 0
for ($i = 1; $i -le $Requests; $i++) {
    $a = Get-Random -Minimum 1 -Maximum 100
    $b = Get-Random -Minimum 1 -Maximum 100
    $url = switch ($i % 5) {
        0 { "$calc/resultats" }
        1 { "$stats/moyenne?a=$a&b=$b" }
        2 { "$calc/somme?a=abc&b=$b" }   # bad input -> 400
        default { "$calc/somme?a=$a&b=$b" }
    }
    try {
        Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 10 | Out-Null
        $ok++
    } catch {
        $fail++
    }
    if ($i % 20 -eq 0) { Write-Host "  $i sent  ok=$ok  errors=$fail" }
    Start-Sleep -Milliseconds $DelayMs
}
Write-Host "Done. ok=$ok errors=$fail" -ForegroundColor Cyan
Write-Host "Grafana:    http://localhost:3000"
Write-Host "Prometheus: http://localhost:9090/targets"
