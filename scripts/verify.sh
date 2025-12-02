#!/bin/bash

echo "=========================================="
echo "Verification Script"
echo "=========================================="

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check Docker
echo -e "${YELLOW}Checking Docker...${NC}"
if command -v docker &> /dev/null; then
    echo -e "${GREEN}✓ Docker installed${NC}"
else
    echo -e "${RED}✗ Docker not found${NC}"
fi

# Check Docker Compose
echo -e "${YELLOW}Checking Docker Compose...${NC}"
if command -v docker-compose &> /dev/null || docker compose version &> /dev/null; then
    echo -e "${GREEN}✓ Docker Compose installed${NC}"
else
    echo -e "${RED}✗ Docker Compose not found${NC}"
fi

# Check running containers
echo -e "${YELLOW}Checking running containers...${NC}"
containers=$(docker ps --format "{{.Names}}" 2>/dev/null)
if [ -z "$containers" ]; then
    echo -e "${RED}✗ No containers running${NC}"
else
    echo -e "${GREEN}Running containers:${NC}"
    echo "$containers"
fi

# Check app health
echo -e "${YELLOW}Checking app health...${NC}"
if curl -f http://localhost:3000/health &> /dev/null; then
    echo -e "${GREEN}✓ App is healthy${NC}"
else
    echo -e "${RED}✗ App health check failed${NC}"
fi

# Check Jenkins
echo -e "${YELLOW}Checking Jenkins...${NC}"
if curl -f http://localhost:8080 &> /dev/null; then
    echo -e "${GREEN}✓ Jenkins is accessible${NC}"
else
    echo -e "${RED}✗ Jenkins not accessible${NC}"
fi

# Check Prometheus
echo -e "${YELLOW}Checking Prometheus...${NC}"
if curl -f http://localhost:9090 &> /dev/null; then
    echo -e "${GREEN}✓ Prometheus is accessible${NC}"
else
    echo -e "${RED}✗ Prometheus not accessible${NC}"
fi

# Check Grafana
echo -e "${YELLOW}Checking Grafana...${NC}"
if curl -f http://localhost:3001 &> /dev/null; then
    echo -e "${GREEN}✓ Grafana is accessible${NC}"
else
    echo -e "${RED}✗ Grafana not accessible${NC}"
fi

# Check Minikube (if installed)
echo -e "${YELLOW}Checking Minikube...${NC}"
if command -v minikube &> /dev/null; then
    if minikube status &> /dev/null; then
        echo -e "${GREEN}✓ Minikube is running${NC}"
        echo "  Minikube IP: $(minikube ip)"
    else
        echo -e "${YELLOW}⚠ Minikube installed but not running${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Minikube not installed (optional)${NC}"
fi

# Check kubectl (if installed)
echo -e "${YELLOW}Checking kubectl...${NC}"
if command -v kubectl &> /dev/null; then
    echo -e "${GREEN}✓ kubectl installed${NC}"
    if kubectl get nodes &> /dev/null; then
        echo -e "${GREEN}✓ Kubernetes cluster accessible${NC}"
    fi
else
    echo -e "${YELLOW}⚠ kubectl not installed (optional)${NC}"
fi

echo ""
echo "=========================================="
echo "Verification complete!"
echo "=========================================="

