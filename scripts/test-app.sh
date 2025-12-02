#!/bin/bash

echo "Testing DevOps Sample App"
echo "========================="

BASE_URL="http://localhost:3000"

# Test health endpoint
echo -n "Testing /health... "
if curl -f -s "$BASE_URL/health" > /dev/null; then
    echo "✓ PASS"
else
    echo "✗ FAIL"
    exit 1
fi

# Test root endpoint
echo -n "Testing /... "
if curl -f -s "$BASE_URL/" > /dev/null; then
    echo "✓ PASS"
else
    echo "✗ FAIL"
    exit 1
fi

# Test API endpoint
echo -n "Testing /api/data... "
if curl -f -s "$BASE_URL/api/data" > /dev/null; then
    echo "✓ PASS"
else
    echo "✗ FAIL"
    exit 1
fi

# Test metrics endpoint
echo -n "Testing /metrics... "
if curl -f -s "$BASE_URL/metrics" | grep -q "http_requests_total"; then
    echo "✓ PASS"
else
    echo "✗ FAIL"
    exit 1
fi

echo ""
echo "All tests passed! ✓"

