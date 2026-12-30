// تشغيل مخطط PostgreSQL: DATABASE_URL=... npm run migrate
const fs = require('fs');
const path = require('path');
const { Pool } = require('pg');

async function main() {
  if (!process.env.DATABASE_URL) {
    console.error('DATABASE_URL is required');
    process.exit(1);
  }
  const pool = new Pool({ connectionString: process.env.DATABASE_URL });
  const sql = fs.readFileSync(path.join(__dirname, '..', 'db', 'schema.sql'), 'utf8');
  await pool.query(sql);
  await pool.end();
  console.log('90Live schema applied');
}
main().catch(e => { console.error(e); process.exit(1); });
