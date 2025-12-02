# Quick Start Guide

## 🚀 Fastest Way to Get Started

### Step 1: Prerequisites Check

Ensure you have Docker installed:
```bash
docker --version
docker-compose --version
```

### Step 2: Clone and Setup

```bash
# Navigate to project directory
cd Assignment

# Make scripts executable (Linux/Mac)
chmod +x setup.sh scripts/*.sh

# Run setup (Windows users can use Git Bash or WSL)
./setup.sh
```

**For Windows (PowerShell):**
```powershell
# Run setup script
.\setup.sh

# Or manually:
docker-compose up -d
```

### Step 3: Access Services

After setup completes, access:

| Service | URL | Credentials |
|---------|-----|-------------|
| **App** | http://localhost:3000 | - |
| **App (via Nginx)** | http://localhost | - |
| **Jenkins** | http://localhost:8080 | See Step 4 |
| **Prometheus** | http://localhost:9090 | - |
| **Grafana** | http://localhost:3001 | admin/admin |
| **Redis** | localhost:6379 | - |

### Step 4: Get Jenkins Password

```bash
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

Copy the password and use it to unlock Jenkins.

## 📝 Individual Assignment Setup

### Assignment 1: Jenkins CI/CD

1. Access Jenkins: http://localhost:8080
2. Unlock with password from Step 4
3. Install suggested plugins
4. Create admin user
5. Create new Pipeline job:
   - Name: `devops-pipeline`
   - Pipeline from SCM → Git
   - Repository: Your repo URL
   - Script Path: `Jenkinsfile`
6. Build Now

### Assignment 2: Kubernetes (Minikube)

**Install Minikube first:**
- Windows: `choco install minikube` or download from https://minikube.sigs.k8s.io/
- Mac: `brew install minikube`
- Linux: See https://minikube.sigs.k8s.io/docs/start/

**Then run:**
```bash
./scripts/setup-minikube.sh
```

**Or manually:**
```bash
minikube start
minikube addons enable ingress
eval $(minikube docker-env)
cd app && docker build -t devops-sample-app:latest . && cd ..
kubectl apply -f k8s/
minikube service devops-sample-app-service
```

### Assignment 3: Argo CD

```bash
./scripts/setup-argocd.sh
```

Access Argo CD:
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Open: https://localhost:8080
# Username: admin
# Password: (from script output)
```

### Assignment 4: GitHub Actions

1. Push this repo to GitHub
2. Add secrets in GitHub repo settings:
   - `DOCKER_USERNAME`
   - `DOCKER_PASSWORD`
3. Push to main/master branch
4. Check Actions tab

### Assignment 5: Infrastructure Automation

Already running via `docker-compose.yml`! Just verify:

```bash
docker-compose ps
curl http://localhost/health
```

### Assignment 6: Monitoring

1. Access Grafana: http://localhost:3001 (admin/admin)
2. Access Prometheus: http://localhost:9090
3. View app metrics: http://localhost:3000/metrics
4. In Grafana: Add Prometheus data source (already configured)
5. Import dashboard from `monitoring/grafana/dashboards/app-dashboard.json`

### Assignment 7: Incident Simulation

```bash
./scripts/incident-simulation.sh
```

Test endpoints:
```bash
# Memory leak
curl http://localhost:3001/leak

# Random crashes
for i in {1..10}; do curl http://localhost:3001/crash; done

# Monitor
docker logs -f buggy-app
docker stats buggy-app
```

## ✅ Verification Commands

```bash
# Check all containers
docker ps

# Check app health
curl http://localhost:3000/health

# Check Kubernetes (if Minikube is running)
kubectl get pods
kubectl get services

# View logs
docker-compose logs -f app
```

## 🧹 Cleanup

```bash
# Stop all services
docker-compose down

# Remove everything
docker-compose down -v
docker system prune -a

# Stop Minikube
minikube stop
minikube delete
```

## 🆘 Troubleshooting

**Port already in use:**
- Change ports in `docker-compose.yml`
- Or stop conflicting services

**Jenkins won't start:**
```bash
docker logs jenkins
docker-compose restart jenkins
```

**Minikube issues:**
```bash
minikube delete
minikube start
```

**Permission denied (Linux/Mac):**
```bash
chmod +x setup.sh scripts/*.sh
```

## 📚 Next Steps

1. Read full `README.md` for detailed instructions
2. Review `RCA.md` for incident analysis
3. Customize configurations as needed
4. Push to GitHub for GitHub Actions

