const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const client = require('prom-client');

const app = express();
const PORT = process.env.PORT || 5000;
const APP_ENV = process.env.APP_ENV || 'dev';

app.use(cors());
app.use(express.json());
client.collectDefaultMetrics();

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'mysql',
  user: process.env.DB_USER || 'stguser',
  password: process.env.DB_PASSWORD || 'stgpass123',
  database: process.env.DB_NAME || 'srinutechguru_ecommerce',
  port: Number(process.env.DB_PORT || 3306),
  waitForConnections: true,
  connectionLimit: 10
});

app.get('/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'UP', service: 'cap01-backend', env: APP_ENV, brand: 'SrinuTechGuru' });
  } catch (err) {
    res.status(503).json({ status: 'DOWN', error: err.message });
  }
});

app.get('/metrics', async (req, res) => {
  res.set('Content-Type', client.register.contentType);
  res.end(await client.register.metrics());
});

app.get('/api/products', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, name, price FROM products ORDER BY id');
    res.json({ success: true, env: APP_ENV, products: rows });
  } catch (err) {
    res.status(500).json({ success: false, error: err.message });
  }
});

app.listen(PORT, '0.0.0.0', () =>
  console.log(`Cap01 Backend running on :${PORT} (${APP_ENV})`)
);
