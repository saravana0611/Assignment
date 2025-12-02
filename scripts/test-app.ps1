# Test Script for Windows PowerShell

Write-Host "Testing DevOps Sample App" -ForegroundColor Cyan
Write-Host "=========================" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000"

# Test health endpoint
Write-Host -NoNewline "Testing /health... "
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ PASS" -ForegroundColor Green
    } else {
        Write-Host "✗ FAIL" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ FAIL" -ForegroundColor Red
    exit 1
}

# Test root endpoint
Write-Host -NoNewline "Testing /... "
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ PASS" -ForegroundColor Green
    } else {
        Write-Host "✗ FAIL" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ FAIL" -ForegroundColor Red
    exit 1
}

# Test API endpoint
Write-Host -NoNewline "Testing /api/data... "
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/data" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ PASS" -ForegroundColor Green
    } else {
        Write-Host "✗ FAIL" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ FAIL" -ForegroundColor Red
    exit 1
}

# Test metrics endpoint
Write-Host -NoNewline "Testing /metrics... "
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/metrics" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
    if ($response.Content -match "http_requests_total") {
        Write-Host "✓ PASS" -ForegroundColor Green
    } else {
        Write-Host "✗ FAIL" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "✗ FAIL" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "All tests passed! ✓" -ForegroundColor Green

