#!/bin/bash

set -e

echo "=========================================="
echo "DevOps Assignment Setup Script"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Docker is installed
check_docker() {
    echo -e "${YELLOW}Checking Docker installation...${NC}"
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}Docker is not installed. Please install Docker first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}Docker is installed${NC}"
}

# Check if Docker Compose is installed
check_docker_compose() {
    echo -e "${YELLOW}Checking Docker Compose installation...${NC}"
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        echo -e "${RED}Docker Compose is not installed. Please install Docker Compose first.${NC}"
        exit 1
    fi
    echo -e "${GREEN}Docker Compose is installed${NC}"
}

# Build the application
build_app() {
    echo -e "${YELLOW}Building application Docker image...${NC}"
    cd app
    docker build -t devops-sample-app:latest .
    cd ..
    echo -e "${GREEN}Application image built successfully${NC}"
}

# Start services with Docker Compose
start_services() {
    echo -e "${YELLOW}Starting all services with Docker Compose...${NC}"
    docker-compose up -d
    echo -e "${GREEN}Services started${NC}"
}

# Wait for services to be healthy
wait_for_services() {
    echo -e "${YELLOW}Waiting for services to be healthy...${NC}"
    sleep 10
    
    # Check app health
    max_attempts=30
    attempt=0
    while [ $attempt -lt $max_attempts ]; do
        if curl -f http://localhost:3000/health &> /dev/null; then
            echo -e "${GREEN}App is healthy${NC}"
            break
        fi
        attempt=$((attempt + 1))
        sleep 2
    done
    
    if [ $attempt -eq $max_attempts ]; then
        echo -e "${RED}App health check failed${NC}"
    fi
}

# Display service URLs
show_urls() {
    echo ""
    echo -e "${GREEN}=========================================="
    echo "Services are running!"
    echo "==========================================${NC}"
    echo "Application: http://localhost:3000"
    echo "Application (via Nginx): http://localhost"
    echo "Jenkins: http://localhost:8080"
    echo "Prometheus: http://localhost:9090"
    echo "Grafana: http://localhost:3001 (admin/admin)"
    echo "Redis: localhost:6379"
    echo ""
    echo "To get Jenkins initial password, run:"
    echo "  docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword"
    echo ""
}

# Main execution
main() {
    check_docker
    check_docker_compose
    build_app
    start_services
    wait_for_services
    show_urls
}

main

