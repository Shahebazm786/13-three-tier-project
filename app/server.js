require('dotenv').config();
const path = require('path');
const express = require('express');
const { pool, hasDatabase, initDatabase } = require('./db');

const app = express();
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

let demoEmployees = [
  { id: 1, name: 'Ulhas Narwade', department: 'DevOps' },
  { id: 2, name: 'Cloud Messenger', department: 'AWS' }
];
let nextDemoId = 3;
let databaseReady = !hasDatabase;

app.get('/health', (req, res) => {
  const status = databaseReady ? 'healthy' : 'starting';
  res.status(databaseReady ? 200 : 503).json({
    status,
    application: 'employee-management',
    version: process.env.APP_VERSION || 'v1',
    database: hasDatabase ? (databaseReady ? 'connected' : 'starting') : 'demo-mode',
    timestamp: new Date().toISOString()
  });
});

app.get('/employees', async (req, res) => {
  try {
    if (!pool) return res.json(demoEmployees);
    const result = await pool.query('SELECT id, name, department, created_at FROM employees ORDER BY id');
    return res.json(result.rows);
  } catch (error) {
    console.error('GET /employees failed:', error.message);
    return res.status(500).json({ error: 'Database query failed' });
  }
});

app.post('/employees', async (req, res) => {
  const name = String(req.body?.name || '').trim();
  const department = String(req.body?.department || '').trim();
  if (!name || !department) {
    return res.status(400).json({ error: 'Name and department are required' });
  }
  try {
    if (!pool) {
      const employee = { id: nextDemoId++, name, department };
      demoEmployees.push(employee);
      return res.status(201).json(employee);
    }
    const result = await pool.query(
      'INSERT INTO employees (name, department) VALUES ($1, $2) RETURNING id, name, department, created_at',
      [name, department]
    );
    return res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('POST /employees failed:', error.message);
    return res.status(500).json({ error: 'Unable to create employee' });
  }
});

app.get('*', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

if (require.main === module) {
  const port = Number(process.env.PORT || 3000);
  initDatabase()
    .then(() => { databaseReady = true; })
    .catch((error) => console.error('DB not ready:', error.message));
  app.listen(port, '0.0.0.0', () => {
    console.log(`Cloud Messenger Employee Portal listening on port ${port}`);
  });
}

module.exports = app;
