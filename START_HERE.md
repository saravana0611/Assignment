# 🚀 START HERE - Quick Reference Guide

## ⚡ Fastest Way to Get Everything Running

### Windows (PowerShell)
```powershell
cd D:\llm\Assignment
.\setup.ps1
.\scripts\verify.ps1
```

### Linux/Mac
```bash
cd /path/to/Assignment
chmod +x setup.sh scripts/*.sh
./setup.sh
./scripts/verify.sh
```

---

## 📍 Service URLs (After Setup)

| Service | URL | Credentials |
|---------|-----|-------------|
| **App** | http://localhost:3000 | - |
| **App (Nginx)** | http://localhost | - |
| **Jenkins** | http://localhost:8080 | See below |
| **Prometheus** | http://localhost:9090 | - |
| **Grafana** | http://localhost:3001 | admin/admin |
| **Redis** | localhost:6379 | - |

### Get Jenkins Password
```bash
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

---

## ✅ Assignment Checklist

### ✅ Assignment 1: Jenkins CI/CD
- [ ] Jenkins running: http://localhost:8080
- [ ] Pipeline job created
- [ ] Pipeline runs successfully
- [ ] App container running: `docker ps | grep devops-sample-app`

**Quick Test:**
```bash
curl http://localhost:3000/health
```

### ✅ Assignment 2: Kubernetes (Minikube)
- [ ] Minikube installed and running
- [ ] Deploy to Minikube: `./scripts/setup-minikube.sh`
- [ ] Pods running: `kubectl get pods`
- [ ] Service accessible: `minikube service devops-sample-app-service`

**Quick Test:**
```bash
kubectl get pods
kubectl get services
```

### ✅ Assignment 3: Argo CD (Optional)
- [ ] Minikube running
- [ ] Install Argo CD: `./scripts/setup-argocd.sh`
- [ ] Access: `kubectl port-forward svc/argocd-server -n argocd 8080:443`
- [ ] Create app in Argo CD UI

### ✅ Assignment 4: GitHub Actions
- [ ] Push repo to GitHub
- [ ] Add secrets: `DOCKER_USERNAME`, `DOCKER_PASSWORD`
- [ ] Push to main branch
- [ ] Check Actions tab

### ✅ Assignment 5: Infrastructure Automation
- [ ] All services running: `docker-compose ps`
- [ ] Health checks passing: `curl http://localhost/health`
- [ ] Services communicate properly

### ✅ Assignment 6: Monitoring
- [ ] Prometheus: http://localhost:9090
- [ ] Grafana: http://localhost:3001 (admin/admin)
- [ ] Metrics visible: `curl http://localhost:3000/metrics`
- [ ] Dashboard imported in Grafana

### ✅ Assignment 7: Incident Simulation
- [ ] Start buggy app: `./scripts/incident-simulation.sh`
- [ ] Test endpoints: http://localhost:3001/leak, /crash, /slow
- [ ] Capture logs: `docker logs buggy-app > incident-logs.txt`
- [ ] Review RCA.md

---

## 🔧 Common Commands

### Docker Compose
```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# Restart a service
docker-compose restart jenkins
```

### Docker
```bash
# List containers
docker ps

# View logs
docker logs <container-name>

# Execute command in container
docker exec -it <container-name> sh

# Remove all containers
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)
```

### Kubernetes (Minikube)
```bash
# Start Minikube
minikube start

# Check status
minikube status

# Get Minikube IP
minikube ip

# Access service
minikube service <service-name>

# View pods
kubectl get pods

# View logs
kubectl logs <pod-name>

# Delete everything
kubectl delete -f k8s/
```

---

## 🐛 Troubleshooting

### Port Already in Use
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Linux/Mac
lsof -i :3000
kill -9 <PID>
```

### Docker Not Running
- Start Docker Desktop
- Wait for it to fully start
- Verify: `docker ps`

### Jenkins Issues
```bash
# Check logs
docker logs jenkins

# Restart
docker-compose restart jenkins

# Check permissions
docker exec jenkins ls -la /var/jenkins_home
```

### Minikube Issues
```bash
# Reset Minikube
minikube delete
minikube start

# Check virtualization
minikube start --driver=hyperv  # Windows
```

---

## 📚 Documentation Files

- **README.md** - Complete documentation
- **QUICKSTART.md** - Quick start guide
- **RUN_LOCALLY.md** - Detailed step-by-step instructions
- **RCA.md** - Root Cause Analysis for incident simulation
- **START_HERE.md** - This file (quick reference)

---

## 🎯 Next Steps

1. ✅ Run `setup.ps1` or `setup.sh`
2. ✅ Verify with `verify.ps1` or `verify.sh`
3. ✅ Complete each assignment
4. ✅ Test everything
5. ✅ Record video walkthrough
6. ✅ Upload to Vimeo
7. ✅ Submit GitHub repo + video link

---

## 📞 Need Help?

1. Check **RUN_LOCALLY.md** for detailed instructions
2. Check **README.md** for comprehensive documentation
3. Review error messages in logs
4. Verify prerequisites are installed

---

## 🎉 Success Criteria

You're done when:
- ✅ All 7 assignments completed
- ✅ All services running and accessible
- ✅ Jenkins pipeline working
- ✅ Kubernetes deployment successful
- ✅ Monitoring stack operational
- ✅ Incident simulation documented
- ✅ Video recorded and uploaded

Good luck! 🚀

