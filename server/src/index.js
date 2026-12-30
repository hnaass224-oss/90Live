// 90Live backend — Node.js (Express) + PostgreSQL + Redis + FCM + Cloudinary/S3.
// يعمل بدون أي خدمة خارجية للتجربة: بدون DATABASE_URL يستخدم ذاكرة مؤقتة،
// وبدون REDIS_URL يستخدم كاش ذاكرة، وبدون مفاتيح FCM/الصور يعطّلها بأمان.
const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

const PORT = process.env.PORT || 8080;
const JWT_SECRET = process.env.JWT_SECRET || 'change-me-in-production';

// ---------- PostgreSQL (اختياري عند التجربة) ----------
let pool = null;
if (process.env.DATABASE_URL) {
  const { Pool } = require('pg');
  pool = new Pool({ connectionString: process.env.DATABASE_URL });
}
const mem = { users: [], news: [], ads: [], images: [], views: 0 };

// ---------- Redis cache (اختياري) ----------
let redis = null;
const memCache = new Map();
async function initRedis() {
  if (!process.env.REDIS_URL) return;
  try {
    const { createClient } = require('redis');
    redis = createClient({ url: process.env.REDIS_URL, socket: { connectTimeout: 5000, reconnectStrategy: false } });
    redis.on('error', () => {});
    await redis.connect();
  } catch (_) { redis = null; }
}
async function cacheGet(key) {
  if (redis) { try { return await redis.get(key); } catch (_) {} }
  const hit = memCache.get(key);
  return hit && hit.exp > Date.now() ? hit.value : null;
}
async function cacheSet(key, value, ttlSec = 60) {
  if (redis) { try { await redis.set(key, value, { EX: ttlSec }); return; } catch (_) {} }
  memCache.set(key, { value, exp: Date.now() + ttlSec * 1000 });
}

// ---------- FCM push (Firebase Cloud Messaging) ----------
async function sendPush(title, body) {
  const key = process.env.FCM_SERVER_KEY;
  if (!key) return { sent: false, reason: 'FCM_SERVER_KEY not set' };
  const res = await fetch('https://fcm.googleapis.com/fcm/send', {
    method: 'POST',
    headers: { Authorization: `key=${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ to: '/topics/all', notification: { title, body } }),
  });
  return { sent: res.ok, status: res.status };
}

// ---------- Image storage: Cloudinary أو S3 ----------
function imageStorageInfo() {
  if (process.env.CLOUDINARY_URL) return { provider: 'cloudinary', configured: true };
  if (process.env.S3_BUCKET) return { provider: 's3', configured: true };
  return { provider: 'none', configured: false };
}

const app = express();
app.use(cors());
app.use(express.json({ limit: '2mb' }));

function auth(requiredRole) {
  return (req, res, next) => {
    const token = (req.headers.authorization || '').replace('Bearer ', '');
    try {
      req.user = jwt.verify(token, JWT_SECRET);
    } catch (_) {
      return res.status(401).json({ error: 'unauthorized' });
    }
    if (requiredRole && req.user.role !== requiredRole && req.user.role !== 'admin') {
      return res.status(403).json({ error: 'forbidden' });
    }
    next();
  };
}

// ---------- Health / stats ----------
app.get('/health', (req, res) => res.json({
  ok: true,
  database: pool ? 'postgresql' : 'memory (set DATABASE_URL)',
  cache: redis ? 'redis' : 'memory (set REDIS_URL)',
  images: imageStorageInfo(),
  push: process.env.FCM_SERVER_KEY ? 'fcm' : 'disabled (set FCM_SERVER_KEY)',
}));
app.get('/stats', async (req, res) => {
  if (pool) {
    const [u, n, v] = await Promise.all([
      pool.query('SELECT count(*) FROM users'),
      pool.query('SELECT count(*) FROM news'),
      pool.query('SELECT count(*) FROM page_views'),
    ]);
    return res.json({ users: +u.rows[0].count, news: +n.rows[0].count, views: +v.rows[0].count });
  }
  res.json({ users: mem.users.length, news: mem.news.length, views: mem.views });
});

// ---------- Auth: نظام آمن خاص (JWT + bcrypt) أو Firebase Auth لاحقاً ----------
app.post('/auth/register', async (req, res) => {
  const { name, email, password } = req.body || {};
  if (!name || !email || !password) return res.status(400).json({ error: 'missing fields' });
  const hash = await bcrypt.hash(password, 10);
  let user;
  if (pool) {
    const r = await pool.query(
      'INSERT INTO users(name,email,password_hash) VALUES($1,$2,$3) RETURNING id,name,email,role',
      [name, email, hash]);
    user = r.rows[0];
  } else {
    if (mem.users.some(u => u.email === email)) return res.status(409).json({ error: 'email exists' });
    user = { id: String(mem.users.length + 1), name, email, role: 'user', password_hash: hash };
    mem.users.push(user);
  }
  const token = jwt.sign({ id: user.id, role: user.role }, JWT_SECRET, { expiresIn: '30d' });
  res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
});
app.post('/auth/login', async (req, res) => {
  const { email, password } = req.body || {};
  let user;
  if (pool) {
    const r = await pool.query('SELECT * FROM users WHERE email=$1', [email]);
    user = r.rows[0];
  } else {
    user = mem.users.find(u => u.email === email);
  }
  if (!user || !(await bcrypt.compare(password || '', user.password_hash))) {
    return res.status(401).json({ error: 'invalid credentials' });
  }
  const token = jwt.sign({ id: user.id, role: user.role }, JWT_SECRET, { expiresIn: '30d' });
  res.json({ token, user: { id: user.id, name: user.name, email: user.email, role: user.role } });
});

// ---------- News CRUD (لوحة الإدارة) ----------
app.get('/news', async (req, res) => {
  const cached = await cacheGet('news');
  if (cached) return res.json(JSON.parse(cached));
  let rows;
  if (pool) {
    rows = (await pool.query('SELECT * FROM news ORDER BY created_at DESC LIMIT 100')).rows;
  } else rows = mem.news;
  await cacheSet('news', JSON.stringify(rows), 60);
  res.json(rows);
});
app.post('/news', auth('editor'), async (req, res) => {
  const { title, body = '', image_url = '', source = '90Live', link = '' } = req.body || {};
  if (!title) return res.status(400).json({ error: 'title required' });
  let row;
  if (pool) {
    row = (await pool.query(
      'INSERT INTO news(title,body,image_url,source,link,author_id) VALUES($1,$2,$3,$4,$5,$6) RETURNING *',
      [title, body, image_url, source, link, req.user.id])).rows[0];
  } else {
    row = { id: String(Date.now()), title, body, image_url, source, link };
    mem.news.unshift(row);
  }
  await cacheSet('news', '', 1);
  res.json(row);
});
app.put('/news/:id', auth('editor'), async (req, res) => {
  const { title, body, image_url, source, link } = req.body || {};
  if (pool) {
    const r = await pool.query(
      `UPDATE news SET title=COALESCE($2,title), body=COALESCE($3,body),
       image_url=COALESCE($4,image_url), source=COALESCE($5,source),
       link=COALESCE($6,link), updated_at=now() WHERE id=$1 RETURNING *`,
      [req.params.id, title, body, image_url, source, link]);
    return res.json(r.rows[0] || { error: 'not found' });
  }
  const row = mem.news.find(n => n.id === req.params.id);
  if (!row) return res.status(404).json({ error: 'not found' });
  Object.assign(row, { title, body, image_url, source, link });
  res.json(row);
});
app.delete('/news/:id', auth('editor'), async (req, res) => {
  if (pool) await pool.query('DELETE FROM news WHERE id=$1', [req.params.id]);
  else mem.news = mem.news.filter(n => n.id !== req.params.id);
  res.json({ ok: true });
});

// ---------- Ads / broadcast / images ----------
app.get('/ads', async (req, res) => {
  if (pool) return res.json((await pool.query('SELECT * FROM ads WHERE enabled ORDER BY created_at DESC')).rows);
  res.json(mem.ads);
});
app.post('/ads', auth('admin'), async (req, res) => {
  const { text, link = '' } = req.body || {};
  if (!text) return res.status(400).json({ error: 'text required' });
  if (pool) {
    return res.json((await pool.query('INSERT INTO ads(text,link) VALUES($1,$2) RETURNING *', [text, link])).rows[0]);
  }
  const ad = { id: String(Date.now()), text, link, enabled: true };
  mem.ads.unshift(ad);
  res.json(ad);
});
app.post('/notify', auth('editor'), async (req, res) => {
  const { title = '90Live إشعار مباشر', body } = req.body || {};
  if (!body) return res.status(400).json({ error: 'body required' });
  res.json(await sendPush(title, body));
});
app.post('/images', auth('editor'), async (req, res) => {
  // الرفع الفعلي يتم من العميل إلى Cloudinary/S3 بتوقيع الخادم؛ هنا نسجل الرابط.
  const { url } = req.body || {};
  if (!url) return res.status(400).json({ error: 'url required' });
  const info = imageStorageInfo();
  if (pool) {
    return res.json((await pool.query('INSERT INTO images(url,storage) VALUES($1,$2) RETURNING *', [url, info.provider])).rows[0]);
  }
  const img = { id: String(Date.now()), url, storage: info.provider };
  mem.images.unshift(img);
  res.json(img);
});

// ---------- Matches proxy with Redis cache (ESPN) ----------
app.get('/matches/:league', async (req, res) => {
  const key = `matches:${req.params.league}`;
  const cached = await cacheGet(key);
  if (cached) return res.json(JSON.parse(cached));
  const r = await fetch(`https://site.api.espn.com/apis/site/v2/sports/soccer/${req.params.league}/scoreboard`);
  const data = await r.json();
  await cacheSet(key, JSON.stringify(data), 60);
  res.json(data);
});

// افتح المنفذ فوراً حتى لا تتأخر Render، واتصل بـ Redis بالخلفية بمهلة.
app.listen(PORT, () => console.log(`90Live server on :${PORT}`));
Promise.race([
  initRedis(),
  new Promise(r => setTimeout(r, 8000)),
]).catch(() => {});
