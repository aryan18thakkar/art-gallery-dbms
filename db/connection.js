// db/connection.js
const oracledb = require('oracledb');
require('dotenv').config();

// Use thin mode — no Oracle Client libs needed
oracledb.initOracleClient = undefined;

let pool;

async function initPool() {
  try {
    pool = await oracledb.createPool({
      user:             process.env.DB_USER,
      password:         process.env.DB_PASSWORD,
      connectionString: process.env.DB_CONNECTION_STRING,
      poolMin:          2,
      poolMax:          10,
      poolIncrement:    1,
    });
    console.log('✅  Oracle connection pool created');
  } catch (err) {
    console.error('❌  Failed to create Oracle pool:', err.message);
    process.exit(1);
  }
}

async function getConnection() {
  if (!pool) throw new Error('Pool not initialised — call initPool() first');
  return pool.getConnection();
}

async function closePool() {
  if (pool) await pool.close(0);
}

// Helper: execute a single SQL statement and auto-release the connection
async function execute(sql, binds = [], opts = {}) {
  const conn = await getConnection();
  try {
    const defaultOpts = { outFormat: oracledb.OUT_FORMAT_OBJECT, autoCommit: true };
    const result = await conn.execute(sql, binds, { ...defaultOpts, ...opts });
    return result;
  } finally {
    await conn.close();
  }
}

// Helper: call a stored procedure (no result set returned)
async function callProcedure(sql, binds = []) {
  const conn = await getConnection();
  try {
    await conn.execute(sql, binds, { autoCommit: true });
  } finally {
    await conn.close();
  }
}

module.exports = { initPool, getConnection, closePool, execute, callProcedure };
