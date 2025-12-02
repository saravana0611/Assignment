# Root Cause Analysis (RCA) - Buggy App Incident

## Incident Summary
**Date**: [Date of incident]  
**Severity**: High  
**Status**: Resolved  
**Affected Service**: Buggy App (Port 3001)

## Symptoms
1. Application crashes intermittently
2. Memory usage continuously increases
3. Response times are unpredictable
4. Database connection errors occur randomly

## Timeline
- **T+0**: Initial reports of application instability
- **T+5min**: Investigation started, logs collected
- **T+15min**: Identified multiple issues in codebase
- **T+30min**: Root causes identified
- **T+45min**: Fixes proposed and implemented

## Root Causes

### 1. Memory Leak (`/leak` endpoint)
**Root Cause**: 
- Unbounded array growth in `memoryLeak` variable
- No cleanup mechanism
- Each request adds 10,000 arrays of 1,000 elements

**Impact**: 
- Memory consumption grows indefinitely
- Eventually leads to OOM (Out of Memory) errors
- Application becomes unresponsive

**Fix**:
```javascript
// Remove the memory leak
app.get('/leak', (req, res) => {
  res.json({ message: 'Endpoint removed - was causing memory leak' });
});
```

### 2. Random Crashes (`/crash` endpoint)
**Root Cause**:
- `process.exit(1)` called on every 5th request
- No graceful shutdown mechanism
- No error handling

**Impact**:
- Application terminates unexpectedly
- Service becomes unavailable
- Requires manual restart

**Fix**:
```javascript
app.get('/crash', (req, res) => {
  // Instead of crashing, return error response
  res.status(500).json({ 
    error: 'Simulated error (would have crashed before)',
    count: requestCount 
  });
});
```

### 3. Slow Responses (`/slow` endpoint)
**Root Cause**:
- Random delays up to 5 seconds
- No timeout mechanism
- Blocks event loop

**Impact**:
- Poor user experience
- Connection timeouts
- Resource exhaustion

**Fix**:
```javascript
app.get('/slow', async (req, res) => {
  // Add timeout
  const delay = Math.min(Math.random() * 1000, 500); // Max 500ms
  await new Promise(resolve => setTimeout(resolve, delay));
  res.json({ message: 'Response', delay: delay });
});
```

### 4. Database Connection Errors (`/db-error` endpoint)
**Root Cause**:
- No retry mechanism
- No connection pooling
- Unhandled exceptions

**Impact**:
- Random failures
- Poor error messages
- No recovery mechanism

**Fix**:
```javascript
app.get('/db-error', async (req, res) => {
  try {
    // Implement retry logic
    let attempts = 0;
    while (attempts < 3) {
      try {
        // Simulate DB connection
        if (Math.random() < 0.4) throw new Error('DB connection failed');
        return res.json({ message: 'Database OK' });
      } catch (err) {
        attempts++;
        if (attempts >= 3) throw err;
        await new Promise(resolve => setTimeout(resolve, 1000));
      }
    }
  } catch (err) {
    res.status(503).json({ error: 'Database unavailable' });
  }
});
```

## Prevention Measures

1. **Add Health Checks**: Implement comprehensive health checks
2. **Resource Limits**: Set memory and CPU limits in containers
3. **Monitoring**: Add Prometheus metrics and alerts
4. **Error Handling**: Implement proper error handling and logging
5. **Testing**: Add load testing and chaos engineering tests
6. **Code Review**: Enforce code review process
7. **Resource Monitoring**: Monitor memory, CPU, and response times

## Action Items

- [ ] Remove memory leak code
- [ ] Replace process.exit() with proper error handling
- [ ] Add timeout mechanisms
- [ ] Implement retry logic for database connections
- [ ] Add comprehensive logging
- [ ] Set up alerts for resource usage
- [ ] Add integration tests
- [ ] Document error handling patterns

## Lessons Learned

1. Always handle errors gracefully
2. Monitor resource usage continuously
3. Implement proper timeout mechanisms
4. Use connection pooling for databases
5. Add comprehensive logging
6. Test failure scenarios

