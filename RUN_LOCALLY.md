# Steps to Run and Verify Locally

## 🎯 Quick Start (All Assignments)

### For Windows Users

1. **Open PowerShell as Administrator**

2. **Navigate to project directory:**
   ```powershell
   cd D:\llm\Assignment
   ```

3. **Run the setup script:**
   ```powershell
   .\setup.ps1
   ```

4. **Verify everything is running:**
   ```powershell
   .\scripts\verify.ps1
   ```

### For Linux/Mac Users

1. **Open terminal and navigate to project:**
   ```bash
   cd /path/to/Assignment
   ```

2. **Make scripts executable:**
   ```bash
   chmod +x setup.sh scripts/*.sh
   ```

3. **Run setup:**
   ```bash
   ./setup.sh
   ```

4. **Verify:**
   ```bash
   ./scripts/verify.sh
   ```

---

## 📋 Detailed Step-by-Step Instructions

### Prerequisites Check

```bash
# Check Docker
docker --version
# Should show: Docker version 20.10.x or higher

# Check Docker Compose
docker-compose --version
# OR
docker compose version
```

If not installed:
- **Windows/Mac**: Download [Docker Desktop](https://www.docker.com/products/docker-desktop)
- **Linux**: Follow [Docker installation guide](https://docs.docker.com/engine/install/)

---

## Assignment 1: Jenkins CI/CD Pipeline

### Step 1: Start Jenkins

```bash
# Start Jenkins container
docker-compose up -d jenkins

# Wait for Jenkins to start (30-60 seconds)
# Check logs
docker logs -f jenkins
```

### Step 2: Access Jenkins

1. Open browser: **http://localhost:8080**

2. Get initial admin password:
   ```bash
   docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
   ```

3. Copy the password and paste it in Jenkins unlock screen

4. Click **"Install suggested plugins"**

5. Create admin user (or skip)

6. Click **"Start using Jenkins"**

### Step 3: Create Pipeline Job

1. Click **"New Item"**

2. Enter name: `devops-pipeline`

3. Select **"Pipeline"** → Click **"OK"**

4. Scroll to **"Pipeline"** section

5. Select:
   - **Definition**: Pipeline script from SCM
   - **SCM**: Git
   - **Repository URL**: Your GitHub repo URL (or use local path)
   - **Script Path**: `Jenkinsfile`

6. Click **"Save"**

### Step 4: Run Pipeline

1. Click **"Build Now"**

2. Click on the build number to see progress

3. Click **"Console Output"** to see logs

### Step 5: Verify

```bash
# Check if container is running
docker ps | grep devops-sample-app

# Test the app
curl http://localhost:3000/health
# OR in browser: http://localhost:3000/health
```

**Expected Result:**
```json
{"status":"healthy","timestamp":"2024-..."}
```

---

## Assignment 2: Kubernetes with Minikube

### Step 1: Install Minikube

**Windows:**
```powershell
# Using Chocolatey
choco install minikube

# OR download from: https://minikube.sigs.k8s.io/docs/start/
```

**Mac:**
```bash
brew install minikube
```

**Linux:**
```bash
# Download binary
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
```

### Step 2: Install kubectl

**Windows:**
```powershell
choco install kubernetes-cli
```

**Mac:**
```bash
brew install kubectl
```

**Linux:**
```bash
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
```

### Step 3: Start Minikube

```bash
# Start Minikube
minikube start

# Enable ingress addon
minikube addons enable ingress

# Verify
minikube status
```

### Step 4: Build and Deploy

**Option A: Using script**
```bash
./scripts/setup-minikube.sh
```

**Option B: Manual**
```bash
# Set Docker environment to Minikube
eval $(minikube docker-env)

# Build image
cd app
docker build -t devops-sample-app:latest .
cd ..

# Apply Kubernetes manifests
kubectl apply -f k8s/

# Wait for deployment
kubectl rollout status deployment/devops-sample-app --timeout=2m
```

### Step 5: Verify

```bash
# Check pods
kubectl get pods
# Should show: devops-sample-app-xxxxx   1/1   Running

# Check services
kubectl get services
# Should show: devops-sample-app-service   NodePort

# Access the app
minikube service devops-sample-app-service
# This will open browser automatically

# OR get URL
minikube service devops-sample-app-service --url
```

### Step 6: Test Ingress (Bonus)

```bash
# Get Minikube IP
minikube ip

# Add to hosts file
# Windows: C:\Windows\System32\drivers\etc\hosts
# Linux/Mac: /etc/hosts
# Add line: <minikube-ip> app.local

# Access
curl http://app.local
# OR in browser: http://app.local
```

---

## Assignment 3: Argo CD (GitOps)

### Step 1: Ensure Minikube is Running

```bash
minikube start
```

### Step 2: Install Argo CD

**Option A: Using script**
```bash
./scripts/setup-argocd.sh
```

**Option B: Manual**
```bash
# Create namespace
kubectl create namespace argocd

# Install Argo CD
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for Argo CD to be ready
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd
```

### Step 3: Access Argo CD

```bash
# Port forward
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

1. Open browser: **https://localhost:8080** (accept self-signed certificate)
2. Username: `admin`
3. Password: (from command above)

### Step 4: Create Application

1. Click **"New App"**

2. Fill in:
   - **Application Name**: `devops-sample-app`
   - **Project Name**: `default`
   - **Repository URL**: Your GitHub repo URL
   - **Path**: `k8s`
   - **Cluster URL**: `https://kubernetes.default.svc`
   - **Namespace**: `default`

3. Click **"Create"**

4. Click **"Sync"** → **"Synchronize"**

### Step 5: Test GitOps

1. Edit `k8s/deployment.yaml` (change image version or replicas)
2. Commit and push to Git
3. Argo CD will detect and sync automatically
4. Watch in Argo CD UI

---

## Assignment 4: GitHub Actions

### Step 1: Push to GitHub

```bash
# Initialize git (if not already)
git init
git add .
git commit -m "Initial commit"

# Create repo on GitHub, then:
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git push -u origin main
```

### Step 2: Configure Secrets

1. Go to GitHub repo → **Settings** → **Secrets and variables** → **Actions**

2. Add secrets:
   - **Name**: `DOCKER_USERNAME` → **Value**: Your Docker Hub username
   - **Name**: `DOCKER_PASSWORD` → **Value**: Your Docker Hub password/token

### Step 3: Trigger Workflow

```bash
# Make a change and push
echo "# Test" >> README.md
git add README.md
git commit -m "Trigger CI/CD"
git push
```

### Step 4: Verify

1. Go to GitHub repo → **Actions** tab
2. Click on the workflow run
3. Watch it execute
4. Check Docker Hub for pushed image

---

## Assignment 5: Infrastructure Automation

### Step 1: Start All Services

```bash
# Start everything
docker-compose up -d

# Check status
docker-compose ps
```

### Step 2: Verify Services

```bash
# App
curl http://localhost:3000/health

# App via Nginx
curl http://localhost/health

# Jenkins
curl http://localhost:8080

# Prometheus
curl http://localhost:9090

# Grafana
curl http://localhost:3001
```

### Step 3: Check Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f app
docker-compose logs -f jenkins
```

### Step 4: Health Checks

```bash
# Check container health
docker ps
# Look for "healthy" status

# Check app metrics
curl http://localhost:3000/metrics
```

---

## Assignment 6: Monitoring Stack

### Step 1: Access Prometheus

1. Open browser: **http://localhost:9090**

2. Check targets: **Status** → **Targets**
   - Should show `app:3000` as UP

3. Query metrics:
   - Type: `http_requests_total`
   - Click **Execute**

### Step 2: Access Grafana

1. Open browser: **http://localhost:3001**

2. Login:
   - Username: `admin`
   - Password: `admin`

3. Add Prometheus data source (if not auto-configured):
   - **Configuration** → **Data Sources** → **Add data source**
   - Select **Prometheus**
   - URL: `http://prometheus:9090`
   - Click **Save & Test**

### Step 3: Create Dashboard

1. **Dashboards** → **Import**

2. Upload `monitoring/grafana/dashboards/app-dashboard.json`

3. Select Prometheus data source

4. Click **Import**

### Step 4: Generate Traffic

```bash
# Generate some requests
for i in {1..100}; do
  curl http://localhost:3000/ > /dev/null
  curl http://localhost:3000/api/data > /dev/null
done
```

### Step 5: View Metrics

- Check Grafana dashboard
- Check Prometheus queries
- View app metrics: http://localhost:3000/metrics

---

## Assignment 7: Incident Simulation

### Step 1: Start Buggy App

```bash
# Using script
./scripts/incident-simulation.sh

# OR manually
cd buggy-app
docker build -t buggy-app:latest .
docker run -d --name buggy-app -p 3001:3001 buggy-app:latest
cd ..
```

### Step 2: Test Memory Leak

```bash
# Call leak endpoint multiple times
for i in {1..20}; do
  curl http://localhost:3001/leak
  echo "Request $i"
done

# Monitor memory
docker stats buggy-app
```

### Step 3: Test Random Crashes

```bash
# This will crash the app
for i in {1..10}; do
  curl http://localhost:3001/crash
  sleep 1
done

# Check if container restarted
docker ps -a | grep buggy-app
```

### Step 4: Capture Logs

```bash
# View logs
docker logs buggy-app > incident-logs.txt

# Follow logs
docker logs -f buggy-app
```

### Step 5: Analyze

1. Review logs in `incident-logs.txt`
2. Check `RCA.md` for analysis
3. Identify root causes
4. Propose fixes

### Step 6: Cleanup

```bash
docker stop buggy-app
docker rm buggy-app
```

---

## 🔍 Verification Checklist

Run this after setup:

```bash
# Windows
.\scripts\verify.ps1

# Linux/Mac
./scripts/verify.sh
```

### Manual Verification

- [ ] Docker containers running: `docker ps`
- [ ] App healthy: `curl http://localhost:3000/health`
- [ ] Jenkins accessible: http://localhost:8080
- [ ] Prometheus accessible: http://localhost:9090
- [ ] Grafana accessible: http://localhost:3001
- [ ] Metrics endpoint: `curl http://localhost:3000/metrics`
- [ ] Kubernetes pods (if Minikube): `kubectl get pods`
- [ ] Argo CD (if installed): https://localhost:8080

---

## 🐛 Common Issues & Solutions

### Issue: Port already in use

**Solution:**
```bash
# Find process using port (Windows)
netstat -ano | findstr :3000

# Kill process (Windows)
taskkill /PID <PID> /F

# Find process (Linux/Mac)
lsof -i :3000

# Kill process (Linux/Mac)
kill -9 <PID>
```

### Issue: Docker daemon not running

**Solution:**
- Start Docker Desktop
- Wait for it to fully start
- Verify: `docker ps`

### Issue: Jenkins won't start

**Solution:**
```bash
# Check logs
docker logs jenkins

# Restart
docker-compose restart jenkins

# Check permissions
docker exec jenkins ls -la /var/jenkins_home
```

### Issue: Minikube won't start

**Solution:**
```bash
# Delete and recreate
minikube delete
minikube start

# Check virtualization
minikube start --driver=hyperv  # Windows
minikube start --driver=virtualbox  # Mac/Linux
```

### Issue: Permission denied (Linux/Mac)

**Solution:**
```bash
chmod +x setup.sh scripts/*.sh
```

---

## 📊 Expected Results

After running all assignments, you should have:

1. ✅ Jenkins pipeline building and deploying app
2. ✅ App running in Docker container
3. ✅ App deployed to Kubernetes (Minikube)
4. ✅ Argo CD managing deployments
5. ✅ GitHub Actions workflow running
6. ✅ All services orchestrated via Docker Compose
7. ✅ Prometheus collecting metrics
8. ✅ Grafana visualizing metrics
9. ✅ Buggy app demonstrating issues
10. ✅ RCA document completed

---

## 🎥 Video Recording Tips

For your 5-10 minute video:

1. **Introduction** (30s): Overview of assignments
2. **Quick Demo** (2min): Show all services running
3. **Jenkins Pipeline** (1min): Run pipeline, show results
4. **Kubernetes** (1min): Show pods, services, access app
5. **Monitoring** (1min): Show Grafana dashboard
6. **Incident** (1min): Demonstrate buggy app, show logs
7. **RCA** (1min): Explain root causes
8. **Challenges** (1min): What you learned
9. **Conclusion** (30s): Summary

---

## 📝 Next Steps

1. ✅ Run all assignments
2. ✅ Verify everything works
3. ✅ Record video walkthrough
4. ✅ Upload to Vimeo
5. ✅ Submit GitHub repo link
6. ✅ Submit video link

Good luck! 🚀

