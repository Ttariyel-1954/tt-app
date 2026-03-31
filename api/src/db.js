const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || 'postgres',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'temir_tikinti_db',
  user: process.env.DB_USER || 'ttadmin',
  password: process.env.DB_PASS || 'tt2026secure',
});

pool.on('error', (err) => {
  console.error('DB pool xətası:', err.message);
});

module.exports = pool;
