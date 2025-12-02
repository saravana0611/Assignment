#!/bin/bash

set -e

echo "=========================================="
echo "Incident Simulation Script"
echo "=========================================="

# Build buggy app
echo "Building buggy app..."
cd ../buggy-app
docker build -t buggy-app:latest .
cd ../scripts

# Run buggy app
echo "Starting buggy app..."
docker run -d --name buggy-app -p 3001:3001 buggy-app:latest

sleep 5

echo ""
echo "=========================================="
echo "Incident Simulation Started"
echo "=========================================="
echo "Buggy app is running on http://localhost:3001"
echo ""
echo "Available endpoints to test:"
echo "  - /leak    : Memory leak (keep calling this)"
echo "  - /crash   : Random crashes (crashes every 5th request)"
echo "  - /slow    : Slow responses (random delays)"
echo "  - /db-error: Simulated database errors"
echo ""
echo "To monitor:"
echo "  docker logs -f buggy-app"
echo ""
echo "To check resource usage:"
echo "  docker stats buggy-app"
echo ""
echo "To stop:"
echo "  docker stop buggy-app && docker rm buggy-app"
echo ""

