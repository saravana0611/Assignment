const express = require('express');
const app = express();
const PORT = process.env.PORT || 3001;

let requestCount = 0;
let memoryLeak = [];

app.use(express.json());

// Simulated bug: Memory leak
app.get('/leak', (req, res) => {
  // Intentionally create memory leak
  for (let i = 0; i < 10000; i++) {
    memoryLeak.push(new Array(1000).fill('leak'));
  }
  res.json({ message: 'Memory leak created', size: memoryLeak.length });
});

// Simulated bug: Random crashes
app.get('/crash', (req, res) => {
  requestCount++;
  if (requestCount % 5 === 0) {
    // Crash every 5th request
    process.exit(1);
  }
  res.json({ message: 'OK', count: requestCount });
});

// Simulated bug: Slow response
app.get('/slow', async (req, res) => {
  // Randomly slow down
  const delay = Math.random() * 5000;
  await new Promise(resolve => setTimeout(resolve, delay));
  res.json({ message: 'Slow response', delay: delay });
});

// Simulated bug: Database connection error
app.get('/db-error', (req, res) => {
  // Simulate database connection failure
  if (Math.random() < 0.4) {
    throw new Error('Database connection failed');
  }
  res.json({ message: 'Database OK' });
});

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy' });
});

app.listen(PORT, () => {
  console.log(`Buggy app running on port ${PORT}`);
});

// Unhandled error handler
process.on('uncaughtException', (err) => {
  console.error('Uncaught Exception:', err);
  process.exit(1);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('Unhandled Rejection at:', promise, 'reason:', reason);
});

module.exports = app;

