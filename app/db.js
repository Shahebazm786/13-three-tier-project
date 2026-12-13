const { Pool } = require('pg');
const fs = require('node:fs');
const path = require('node:path');

const hasDatabase = Boolean(process.env.DB_HOST && process.env.DB_NAME && process.env.DB_USER && process.env.DB_PASSWORD);

const pool = hasDatabase
  ? new Pool({
      host: process.env.DB_HOST,
      port: Number(process.env.DB_PORT || 5432),
      database: process.env.DB_NAME,
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      ssl: process.env.DB_SSL === 'true'
        ? {
            ca: fs.readFileSync(path.join(__dirname, 'certs', 'rds-global-bundle.pem'), 'utf8'),
            rejectUnauthorized: true
          }
        : false,
      max: 10,
      idleTimeoutMillis: 30000,
      connectionTimeoutMillis: 5000
    })
  : null;

async function initDatabase(retries = 10, delayMs = 3000) {
  if (!pool) return { mode: 'demo' };
  for (let attempt = 1; attempt <= retries; attempt++) {
    try {
      await pool.query(`
        CREATE TABLE IF NOT EXISTS employees (
          id SERIAL PRIMARY KEY,
          name TEXT NOT NULL,
          department TEXT NOT NULL,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        )
      `);
      return { mode: 'postgres' };
    } catch (error) {
      if (attempt === retries) throw error;
      console.warn(`DB init attempt ${attempt}/${retries} failed (${error.message}), retrying in ${delayMs}ms...`);
      await new Promise((resolve) => setTimeout(resolve, delayMs));
    }
  }
}

module.exports = { pool, hasDatabase, initDatabase };
