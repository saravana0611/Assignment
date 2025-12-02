# DevOps Assignment Setup Script for Windows PowerShell

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "DevOps Assignment Setup Script" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# Check if Docker is installed
Write-Host "`nChecking Docker installation..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version
    Write-Host "Docker is installed: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "Docker is not installed. Please install Docker Desktop first." -ForegroundColor Red
    exit 1
}

# Check if Docker Compose is installed
Write-Host "Checking Docker Compose installation..." -ForegroundColor Yellow
try {
    $composeVersion = docker-compose --version
    Write-Host "Docker Compose is installed: $composeVersion" -ForegroundColor Green
} catch {
    try {
        $composeVersion = docker compose version
        Write-Host "Docker Compose is installed: $composeVersion" -ForegroundColor Green
    } catch {
        Write-Host "Docker Compose is not installed. Please install Docker Compose first." -ForegroundColor Red
        exit 1
    }
}

# Build the application
Write-Host "`nBuilding application Docker image..." -ForegroundColor Yellow
Set-Location app
docker build -t devops-sample-app:latest .
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to build Docker image" -ForegroundColor Red
    Set-Location ..
    exit 1
}
Set-Location ..
Write-Host "Application image built successfully" -ForegroundColor Green

# Start services with Docker Compose
Write-Host "`nStarting all services with Docker Compose..." -ForegroundColor Yellow
docker-compose up -d
if ($LASTEXITCODE -ne 0) {
    Write-Host "Failed to start services" -ForegroundColor Red
    exit 1
}
Write-Host "Services started" -ForegroundColor Green

# Wait for services to be healthy
Write-Host "`nWaiting for services to be healthy..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Check app health
$maxAttempts = 30
$attempt = 0
$healthy = $false

while ($attempt -lt $maxAttempts) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "App is healthy" -ForegroundColor Green
            $healthy = $true
            break
        }
    } catch {
        # Continue waiting
    }
    $attempt++
    Start-Sleep -Seconds 2
}

if (-not $healthy) {
    Write-Host "App health check failed (may still be starting)" -ForegroundColor Yellow
}

# Display service URLs
Write-Host ""
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Services are running!" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Green
Write-Host "Application: http://localhost:3000"
Write-Host "Application (via Nginx): http://localhost"
Write-Host "Jenkins: http://localhost:8080"
Write-Host "Prometheus: http://localhost:9090"
Write-Host "Grafana: http://localhost:3001 (admin/admin)"
Write-Host "Redis: localhost:6379"
Write-Host ""
Write-Host "To get Jenkins initial password, run:"
Write-Host "  docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword" -ForegroundColor Cyan
Write-Host ""

