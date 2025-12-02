# Verification Script for Windows PowerShell

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Verification Script" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# Check Docker
Write-Host "`nChecking Docker..." -ForegroundColor Yellow
try {
    docker --version | Out-Null
    Write-Host "✓ Docker installed" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker not found" -ForegroundColor Red
}

# Check Docker Compose
Write-Host "Checking Docker Compose..." -ForegroundColor Yellow
try {
    docker-compose --version | Out-Null
    Write-Host "✓ Docker Compose installed" -ForegroundColor Green
} catch {
    try {
        docker compose version | Out-Null
        Write-Host "✓ Docker Compose installed" -ForegroundColor Green
    } catch {
        Write-Host "✗ Docker Compose not found" -ForegroundColor Red
    }
}

# Check running containers
Write-Host "`nChecking running containers..." -ForegroundColor Yellow
$containers = docker ps --format "{{.Names}}" 2>$null
if ($containers) {
    Write-Host "Running containers:" -ForegroundColor Green
    $containers | ForEach-Object { Write-Host "  $_" }
} else {
    Write-Host "✗ No containers running" -ForegroundColor Red
}

# Check app health
Write-Host "`nChecking app health..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        Write-Host "✓ App is healthy" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ App health check failed" -ForegroundColor Red
}

# Check Jenkins
Write-Host "`nChecking Jenkins..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
    Write-Host "✓ Jenkins is accessible" -ForegroundColor Green
} catch {
    Write-Host "✗ Jenkins not accessible" -ForegroundColor Red
}

# Check Prometheus
Write-Host "`nChecking Prometheus..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:9090" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
    Write-Host "✓ Prometheus is accessible" -ForegroundColor Green
} catch {
    Write-Host "✗ Prometheus not accessible" -ForegroundColor Red
}

# Check Grafana
Write-Host "`nChecking Grafana..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3001" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
    Write-Host "✓ Grafana is accessible" -ForegroundColor Green
} catch {
    Write-Host "✗ Grafana not accessible" -ForegroundColor Red
}

# Check Minikube
Write-Host "`nChecking Minikube..." -ForegroundColor Yellow
try {
    $minikubeStatus = minikube status 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Minikube is running" -ForegroundColor Green
        $ip = minikube ip 2>$null
        if ($ip) {
            Write-Host "  Minikube IP: $ip" -ForegroundColor Cyan
        }
    } else {
        Write-Host "⚠ Minikube installed but not running" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⚠ Minikube not installed (optional)" -ForegroundColor Yellow
}

# Check kubectl
Write-Host "`nChecking kubectl..." -ForegroundColor Yellow
try {
    kubectl version --client 2>$null | Out-Null
    Write-Host "✓ kubectl installed" -ForegroundColor Green
    try {
        kubectl get nodes 2>$null | Out-Null
        Write-Host "✓ Kubernetes cluster accessible" -ForegroundColor Green
    } catch {
        # Cluster not accessible
    }
} catch {
    Write-Host "⚠ kubectl not installed (optional)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Verification complete!" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

