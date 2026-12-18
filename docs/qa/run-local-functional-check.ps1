param([string]$BaseUrl = 'http://localhost:18081')
$ErrorActionPreference = 'Stop'
if ($BaseUrl -notmatch '^http://(localhost|127\.0\.0\.1):\d+$') { throw 'Use a local demo URL only.' }
function Invoke-DemoLogin([string]$Email) {
    $body = @{ email = $Email; password = 'demo1234' } | ConvertTo-Json
    Invoke-RestMethod -Method Post -Uri "$BaseUrl/api/auth/login" -ContentType 'application/json' -Body $body
}
function Get-DemoWallet($Token) {
    Invoke-RestMethod -Uri "$BaseUrl/api/wallet" -Headers @{ Authorization = "Bearer $Token" }
}
$health = Invoke-RestMethod -Uri "$BaseUrl/actuator/health"
$sender = Invoke-DemoLogin 'aarav@ledgerpay.in'
$recipient = Invoke-DemoLogin 'priya@ledgerpay.in'
$senderBefore = Get-DemoWallet $sender.token
$recipientBefore = Get-DemoWallet $recipient.token
$key = [guid]::NewGuid().ToString()
$headers = @{ Authorization = "Bearer $($sender.token)"; 'Idempotency-Key' = $key }
$body = @{ recipientEmail = 'priya@ledgerpay.in'; amount = 1.00; description = 'QA manual idempotency check' } | ConvertTo-Json
$first = Invoke-WebRequest -UseBasicParsing -Method Post -Uri "$BaseUrl/api/transfers" -Headers $headers -ContentType 'application/json' -Body $body
$firstBody = $first.Content | ConvertFrom-Json
$senderAfter = Get-DemoWallet $sender.token
$recipientAfter = Get-DemoWallet $recipient.token
$retry = Invoke-WebRequest -UseBasicParsing -Method Post -Uri "$BaseUrl/api/transfers" -Headers $headers -ContentType 'application/json' -Body $body
$retryBody = $retry.Content | ConvertFrom-Json
$senderRetry = Get-DemoWallet $sender.token
$recipientRetry = Get-DemoWallet $recipient.token
$ledger = Invoke-RestMethod -Uri "$BaseUrl/api/ledger/entries?size=100" -Headers @{ Authorization = "Bearer $($sender.token)" }
$recipientLedger = Invoke-RestMethod -Uri "$BaseUrl/api/ledger/entries?size=100" -Headers @{ Authorization = "Bearer $($recipient.token)" }
$senderEntries = @($ledger.content | Where-Object { $_.transferReference -eq $firstBody.reference })
$recipientEntries = @($recipientLedger.content | Where-Object { $_.transferReference -eq $firstBody.reference })
[ordered]@{
    health = $health.status
    senderOwnerMatches = $senderBefore.ownerEmail -eq 'aarav@ledgerpay.in'
    recipientOwnerMatches = $recipientBefore.ownerEmail -eq 'priya@ledgerpay.in'
    currency = $senderBefore.currency
    senderBefore = $senderBefore.balance
    senderAfter = $senderAfter.balance
    recipientBefore = $recipientBefore.balance
    recipientAfter = $recipientAfter.balance
    firstStatus = [int]$first.StatusCode
    retryStatus = [int]$retry.StatusCode
    sameReference = $firstBody.reference -eq $retryBody.reference
    senderAfterRetry = $senderRetry.balance
    recipientAfterRetry = $recipientRetry.balance
    senderDeltaCorrect = ([decimal]$senderBefore.balance - [decimal]$senderAfter.balance) -eq 1
    recipientDeltaCorrect = ([decimal]$recipientAfter.balance - [decimal]$recipientBefore.balance) -eq 1
    retryBalancesUnchanged = ($senderAfter.balance -eq $senderRetry.balance) -and ($recipientAfter.balance -eq $recipientRetry.balance)
    senderLedgerEntries = @($senderEntries | Select-Object entryType,amount)
    recipientLedgerEntries = @($recipientEntries | Select-Object entryType,amount)
} | ConvertTo-Json -Depth 5
