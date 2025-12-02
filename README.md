# DevOps Assignments - Complete Solution

This repository contains a complete implementation of all 7 DevOps assignments with local setup instructions.

## 📋 Table of Contents

1. [Prerequisites](#prerequisites)
2. [Project Structure](#project-structure)
3. [Assignment 1: CI/CD Pipeline with Jenkins + Docker](#assignment-1-cicd-pipeline-with-jenkins--docker)
4. [Assignment 2: Kubernetes Deployment with Minikube](#assignment-2-kubernetes-deployment-with-minikube)
5. [Assignment 3: GitOps with Argo CD](#assignment-3-gitops-with-argo-cd)
6. [Assignment 4: GitHub Actions CI/CD](#assignment-4-github-actions-cicd)
7. [Assignment 5: Infrastructure Automation](#assignment-5-infrastructure-automation)
8. [Assignment 6: Monitoring Stack](#assignment-6-monitoring-stack)
9. [Assignment 7: Incident Simulation & RCA](#assignment-7-incident-simulation--rca)

## Prerequisites

- **Docker** (version 20.10+)
- **Docker Compose** (version 2.0+)
- **Node.js** (version 18+) - for local development
- **Minikube** (optional, for K8s assignments)
- **kubectl** (optional, for K8s assignments)
- **Git**

### Installation Links

- [Docker Desktop](https://www.docker.com/products/docker-desktop)
- [Minikube](https://minikube.sigs.k8s.io/docs/start/)
- [kubectl](https://kubernetes.io/docs/tasks/tools/)

## Project Structure

```
.
├── app/                    # Sample Node.js application
│   ├── server.js          # Main application file
│   ├── Dockerfile         # Docker image definition
│   ├── package.json       # Node.js dependencies
│   └── test/              # Test files
├── buggy-app/             # Buggy app for incident simulation
├── k8s/                   # Kubernetes manifests
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── monitoring/            # Prometheus & Grafana configs
├── nginx/                 # Nginx configuration
├── argocd/                # Argo CD application config
├── .github/workflows/     # GitHub Actions workflows
├── docker-compose.yml     # All services orchestration
├── Jenkinsfile            # Jenkins pipeline definition
├── setup.sh              # Main setup script
└── scripts/              # Helper scripts
```

## Quick Start

### Option 1: All-in-One Setup (Recommended)

```bash
# Make setup script executable (Linux/Mac)
chmod +x setup.sh

# Run setup script
./setup.sh

# On Windows (PowerShell)
.\setup.sh
```

This will:
- Build the application Docker image
- Start all services (Jenkins, Redis, Nginx, Prometheus, Grafana)
- Wait for services to be healthy
- Display access URLs

### Option 2: Manual Setup

```bash
# Build the app
cd app
docker build -t devops-sample-app:latest .
cd ..

# Start services
docker-compose up -d

# Check status
docker-compose ps
```

## Assignment 1: CI/CD Pipeline with Jenkins + Docker

### Setup

1. **Start Jenkins** (via Docker Compose):
   ```bash
   docker-compose up -d jenkins
   ```

2. **Get Jenkins initial password**:
   ```bash
   docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   ```

3. **Access Jenkins UI**: http://localhost:8080

4. **Install required plugins**:
   - Docker Pipeline
   - Docker
   - GitHub

5. **Create a new Pipeline job**:
   - New Item → Pipeline
   - Name: `devops-pipeline`
   - Pipeline definition: Pipeline script from SCM
   - SCM: Git
   - Repository URL: Your GitHub repo URL
   - Script Path: `Jenkinsfile`

6. **Run the pipeline**:
   - Click "Build Now"
   - Watch the pipeline execute

### Pipeline Stages

1. **Checkout**: Gets code from Git
2. **Install Dependencies**: Runs `npm ci`
3. **Test**: Runs test suite
4. **Build Docker Image**: Creates Docker image
5. **Run Container**: Starts containerized app
6. **Health Check**: Verifies app is running

### Verify

```bash
# Check if container is running
docker ps | grep devops-sample-app

# Test the app
curl http://localhost:3000/health
```

## Assignment 2: Kubernetes Deployment with Minikube

### Setup

1. **Install Minikube** (if not installed):
   ```bash
   # Windows (using Chocolatey)
   choco install minikube
   
   # Or download from: https://minikube.sigs.k8s.io/docs/start/
   ```

2. **Run setup script**:
   ```bash
   chmod +x scripts/setup-minikube.sh
   ./scripts/setup-minikube.sh
   ```

3. **Or manually**:
   ```bash
   # Start Minikube
   minikube start
   
   # Enable ingress
   minikube addons enable ingress
   
   # Build image in Minikube
   eval $(minikube docker-env)
   cd app
   docker build -t devops-sample-app:latest .
   cd ..
   
   # Apply manifests
   kubectl apply -f k8s/
   
   # Wait for deployment
   kubectl rollout status deployment/devops-sample-app
   ```

### Verify

```bash
# Check pods
kubectl get pods

# Check services
kubectl get services

# Access the app
minikube service devops-sample-app-service

# Or via ingress (add to /etc/hosts or C:\Windows\System32\drivers\etc\hosts)
# <minikube-ip> app.local
# Then access: http://app.local
```

### Get Minikube IP

```bash
minikube ip
```

## Assignment 3: GitOps with Argo CD

### Setup

1. **Ensure Minikube is running**:
   ```bash
   minikube start
   ```

2. **Install Argo CD**:
   ```bash
   chmod +x scripts/setup-argocd.sh
   ./scripts/setup-argocd.sh
   ```

3. **Or manually**:
   ```bash
   kubectl create namespace argocd
   kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
   
   # Wait for Argo CD to be ready
   kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
   ```

4. **Access Argo CD UI**:
   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:443
   # Open: https://localhost:8080
   # Username: admin
   # Password: (get from secret)
   kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
   ```

5. **Create Application**:
   - Use the UI or apply `argocd/app.yaml` (update repo URL first)
   ```bash
   # Update argocd/app.yaml with your repo URL
   kubectl apply -f argocd/app.yaml
   ```

### GitOps Workflow

1. Make changes to `k8s/deployment.yaml` (e.g., change image version)
2. Commit and push to Git
3. Argo CD detects changes and syncs automatically
4. Watch deployment update in Argo CD UI

## Assignment 4: GitHub Actions CI/CD

### Setup

1. **Fork/Push this repository to GitHub**

2. **Configure Secrets** (in GitHub repo → Settings → Secrets):
   - `DOCKER_USERNAME`: Your Docker Hub username
   - `DOCKER_PASSWORD`: Your Docker Hub password/token

3. **Workflow is automatically triggered** on push to main/master

### Workflow Steps

1. Checkout code
2. Install dependencies
3. Run tests
4. Build Docker image
5. Push to Docker Hub
6. Deploy to Minikube (if available)

### Verify

- Check Actions tab in GitHub
- View workflow runs and logs
- Verify Docker image in Docker Hub

## Assignment 5: Infrastructure Automation

### Setup

The `docker-compose.yml` file orchestrates all services:

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

### Services Included

- **App**: Sample Node.js application (port 3000)
- **Jenkins**: CI/CD server (port 8080)
- **Redis**: Cache/database (port 6379)
- **Nginx**: Reverse proxy (port 80)
- **Prometheus**: Metrics collection (port 9090)
- **Grafana**: Visualization (port 3001)

### Health Checks

```bash
# Check all services
docker-compose ps

# Check individual service health
curl http://localhost:3000/health
curl http://localhost/health  # via Nginx
```

## Assignment 6: Monitoring Stack

### Setup

Prometheus and Grafana are included in `docker-compose.yml`:

```bash
# Start monitoring stack
docker-compose up -d prometheus grafana

# Or start everything
docker-compose up -d
```

### Access

- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3001
  - Username: `admin`
  - Password: `admin`

### Configure Grafana

1. **Add Prometheus Data Source** (already configured via provisioning)
2. **Import Dashboard**:
   - Go to Dashboards → Import
   - Use dashboard ID or upload `monitoring/grafana/dashboards/app-dashboard.json`

### Metrics Available

- `http_requests_total`: Total HTTP requests
- `http_request_duration_seconds`: Request duration histogram
- Default Node.js metrics (CPU, memory, etc.)

### View Metrics

```bash
# App metrics endpoint
curl http://localhost:3000/metrics

# Prometheus targets
# Visit: http://localhost:9090/targets
```

## Assignment 7: Incident Simulation & RCA

### Setup

1. **Run incident simulation**:
   ```bash
   chmod +x scripts/incident-simulation.sh
   ./scripts/incident-simulation.sh
   ```

2. **Or manually**:
   ```bash
   cd buggy-app
   docker build -t buggy-app:latest .
   docker run -d --name buggy-app -p 3001:3001 buggy-app:latest
   ```

### Simulate Incidents

```bash
# Memory leak (keep calling)
curl http://localhost:3001/leak

# Random crashes
for i in {1..10}; do curl http://localhost:3001/crash; done

# Slow responses
curl http://localhost:3001/slow

# Database errors
curl http://localhost:3001/db-error
```

### Monitor

```bash
# View logs
docker logs -f buggy-app

# Monitor resources
docker stats buggy-app

# Check container status
docker ps -a | grep buggy-app
```

### Root Cause Analysis

See `RCA.md` for detailed analysis of all bugs and proposed fixes.

## Verification Checklist

### ✅ Assignment 1: Jenkins CI/CD
- [ ] Jenkins accessible at http://localhost:8080
- [ ] Pipeline runs successfully
- [ ] Docker image built
- [ ] Container running and healthy

### ✅ Assignment 2: Kubernetes
- [ ] Minikube running
- [ ] Pods in Running state
- [ ] Service accessible
- [ ] Ingress working (if configured)

### ✅ Assignment 3: Argo CD
- [ ] Argo CD installed
- [ ] Application synced
- [ ] Changes auto-deploy from Git

### ✅ Assignment 4: GitHub Actions
- [ ] Workflow runs on push
- [ ] Tests pass
- [ ] Image pushed to registry
- [ ] Deployment successful

### ✅ Assignment 5: Infrastructure
- [ ] All services running
- [ ] Health checks passing
- [ ] Services communicate properly

### ✅ Assignment 6: Monitoring
- [ ] Prometheus collecting metrics
- [ ] Grafana dashboard showing data
- [ ] Custom metrics visible

### ✅ Assignment 7: Incident
- [ ] Buggy app demonstrates issues
- [ ] Logs captured
- [ ] Root cause identified
- [ ] Fixes proposed

## Troubleshooting

### Jenkins won't start
```bash
# Check logs
docker logs jenkins

# Restart
docker-compose restart jenkins
```

### Minikube issues
```bash
# Reset Minikube
minikube delete
minikube start

# Check status
minikube status
```

### Port conflicts
```bash
# Check what's using a port (Windows)
netstat -ano | findstr :3000

# Stop conflicting services or change ports in docker-compose.yml
```

### Docker build fails
```bash
# Clean Docker cache
docker system prune -a

# Rebuild without cache
docker-compose build --no-cache
```

## Cleanup

```bash
# Stop all services
docker-compose down

# Remove volumes (careful: deletes data)
docker-compose down -v

# Stop Minikube
minikube stop
minikube delete

# Remove all containers
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)
```

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Argo CD Documentation](https://argo-cd.readthedocs.io/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Grafana Documentation](https://grafana.com/docs/)

## License

This project is for educational purposes.

## Support

For issues or questions, please open an issue in the repository.

