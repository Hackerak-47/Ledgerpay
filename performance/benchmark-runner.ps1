# LedgerPay - Sequential API performance and accounting audit
param(
    [string]$BaseUrl = "http://localhost:8080",
    [int]$ReadIterations = 100,
    [int]$TransferIterations = 10,
    [decimal]$TransferAmount = 100.00,
    [string]$SenderEmail = "aarav@ledgerpay.in",
    [string]$RecipientEmail = "priya@ledgerpay.in",
    [string]$Password = "demo1234"
)

$ErrorActionPreference = "Stop"

function Get-Percentile {
    param([double[]]$Values, [double]$Percentile)
    if ($Values.Count -eq 0) { return $null }
    # Nearest-rank percentile: rank = ceil(p * n), converted to a zero-based index.
    $index = [Math]::Max(0, [Math]::Ceiling($Percentile * $Values.Count) - 1)
    return $Values[([int]$index)]
}

function Get-LedgerSummary {
    param([hashtable]$Headers)
    return Invoke-RestMethod -Uri "$BaseUrl/api/ledger/summary" -Method Get -Headers $Headers
}

if ($ReadIterations -lt 1 -or $TransferIterations -lt 0 -or $TransferAmount -le 0) {
    throw "ReadIterations must be >= 1, TransferIterations >= 0, and TransferAmount > 0."
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " LedgerPay Sequential Performance & Accounting Audit" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Target: $BaseUrl"
Write-Host "This runner performs sequential requests; it is not a concurrency benchmark."

try {
    $health = Invoke-RestMethod -Uri "$BaseUrl/actuator/health" -Method Get -TimeoutSec 5
    Write-Host "Service health: $($health.status)" -ForegroundColor Green
} catch {
    Write-Error "Service health check failed at $BaseUrl. Is the backend running? $_"
    exit 1
}

$loginBody = @{ email = $SenderEmail; password = $Password } | ConvertTo-Json
try {
    $authResp = Invoke-RestMethod -Uri "$BaseUrl/api/auth/login" -Method Post `
        -ContentType "application/json" -Body $loginBody
    $headers = @{ Authorization = "Bearer $($authResp.token)"; "Content-Type" = "application/json" }
} catch {
    Write-Error "Login failed for $SenderEmail. $_"
    exit 1
}

$readLatencies = [System.Collections.Generic.List[double]]::new()
$readFailures = 0
$readRunClock = [System.Diagnostics.Stopwatch]::StartNew()
for ($i = 0; $i -lt $ReadIterations; $i++) {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        Invoke-RestMethod -Uri "$BaseUrl/api/wallet" -Method Get -Headers $headers | Out-Null
        $sw.Stop()
        $readLatencies.Add($sw.Elapsed.TotalMilliseconds)
    } catch {
        $sw.Stop()
        $readFailures++
        Write-Warning "Wallet read $($i + 1) failed: $_"
    }
}
$readRunClock.Stop()

$beforeWallet = Invoke-RestMethod -Uri "$BaseUrl/api/wallet" -Method Get -Headers $headers
$beforeSummary = Get-LedgerSummary -Headers $headers
$transferLatencies = [System.Collections.Generic.List[double]]::new()
$transferErrors = 0
$successfulTransfers = 0
$successfulAmount = [decimal]0
$currency = $beforeWallet.currency
$transferRunClock = [System.Diagnostics.Stopwatch]::StartNew()

for ($j = 0; $j -lt $TransferIterations; $j++) {
    $key = [guid]::NewGuid().ToString()
    $body = @{
        recipientEmail = $RecipientEmail
        amount = $TransferAmount
        description = "Sequential benchmark transfer $($j + 1)"
    } | ConvertTo-Json
    $transferHeaders = @{
        Authorization = "Bearer $($authResp.token)"
        "Content-Type" = "application/json"
        "Idempotency-Key" = $key
    }
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/transfers" -Method Post `
            -Headers $transferHeaders -Body $body
        $sw.Stop()
        $transferLatencies.Add($sw.Elapsed.TotalMilliseconds)
        $successfulTransfers++
        $successfulAmount += [decimal]$response.amount
        $currency = $response.currency
    } catch {
        $sw.Stop()
        $transferErrors++
        Write-Warning "Transfer $($j + 1) failed: $_"
    }
}
$transferRunClock.Stop()

$afterWallet = Invoke-RestMethod -Uri "$BaseUrl/api/wallet" -Method Get -Headers $headers
$afterSummary = Get-LedgerSummary -Headers $headers
$expectedBalance = [decimal]$beforeWallet.balance - $successfulAmount
$balanceDelta = [decimal]$afterWallet.balance - $expectedBalance
$debitDelta = [decimal]$afterSummary.totalDebits - [decimal]$beforeSummary.totalDebits
$creditDelta = [decimal]$afterSummary.totalCredits - [decimal]$beforeSummary.totalCredits
$entryDelta = [long]$afterSummary.entryCount - [long]$beforeSummary.entryCount
$expectedDebitDelta = $successfulAmount
$expectedCreditDelta = [decimal]0
$expectedEntryDelta = 2 * $successfulTransfers
$balancePass = ([Math]::Abs([double]$balanceDelta) -lt 0.0001)
$ledgerPass = ([Math]::Abs([double]($debitDelta - $expectedDebitDelta)) -lt 0.0001) -and
    ([Math]::Abs([double]($creditDelta - $expectedCreditDelta)) -lt 0.0001) -and
    ($entryDelta -eq $expectedEntryDelta)

function Show-LatencySummary {
    param([string]$Label, [System.Collections.Generic.List[double]]$Samples, [int]$Failures,
        [int]$Requested, [double]$ElapsedSeconds)
    if ($Samples.Count -gt 0) {
        $sorted = [double[]]@($Samples | Sort-Object)
        $average = ($sorted | Measure-Object -Average).Average
        $rps = if ($elapsedSeconds -gt 0) { [Math]::Round($Samples.Count / $elapsedSeconds, 2) } else { 0 }
        Write-Host ("{0}: n={1}/{2}, avg={3} ms, p50={4} ms, p95={5} ms, p99={6} ms, sample-RPS={7}, failures={8}" -f `
            $Label, $Samples.Count, $Requested, [Math]::Round($average, 2), `
            (Get-Percentile $sorted 0.50), (Get-Percentile $sorted 0.95), `
            (Get-Percentile $sorted 0.99), $rps, $Failures)
    } else {
        Write-Host "$Label`: no successful samples; requested=$Requested, failures=$Failures"
    }
}

Write-Host ""
Show-LatencySummary -Label "GET /api/wallet" -Samples $readLatencies -Failures $readFailures `
    -Requested $ReadIterations -ElapsedSeconds $readRunClock.Elapsed.TotalSeconds
Show-LatencySummary -Label "POST /api/transfers (sequential)" -Samples $transferLatencies -Failures $transferErrors `
    -Requested $TransferIterations -ElapsedSeconds $transferRunClock.Elapsed.TotalSeconds
Write-Host "CPU and heap: NOT MEASURED by this runner."
Write-Host ""
Write-Host "Accounting audit ($currency):"
Write-Host "  Successful transfers: $successfulTransfers / $TransferIterations"
Write-Host "  Successful outgoing amount: $successfulAmount"
Write-Host "  Wallet balance: before=$($beforeWallet.balance), actual=$($afterWallet.balance), expected=$expectedBalance, delta=$balanceDelta"
Write-Host "  Sender ledger deltas: debits=$debitDelta (expected $expectedDebitDelta), credits=$creditDelta (expected $expectedCreditDelta), entries=$entryDelta (expected $expectedEntryDelta)"
Write-Host "  Balance parity: $(if ($balancePass) { 'PASS' } else { 'FAIL' })" -ForegroundColor $(if ($balancePass) { 'Green' } else { 'Red' })
Write-Host "  Sender ledger deltas: $(if ($ledgerPass) { 'PASS' } else { 'FAIL' })" -ForegroundColor $(if ($ledgerPass) { 'Green' } else { 'Red' })
Write-Host "  Global double-entry debit=credit: NOT VERIFIED (summary endpoint is scoped to this wallet)."
Write-Host "=========================================================="

if (-not $balancePass -or -not $ledgerPass -or $readFailures -gt 0 -or $transferErrors -gt 0) {
    exit 2
}
