const express = require('express');
const jwt     = require('jsonwebtoken');
const { getDb, save } = require('../lib/db');

const router  = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'couple-app-secret';

function auth(req, res, next) {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) return res.status(401).json({ error: '未授权' });
  try {
    req.uid = jwt.verify(auth.slice(7), JWT_SECRET).uid;
    next();
  } catch {
    res.status(401).json({ error: 'Token 无效' });
  }
}

function rowToObj(stmt) {
  if (!stmt.step()) { stmt.free(); return null; }
  const obj = stmt.getAsObject();
  stmt.free();
  return obj;
}

function allRows(stmt) {
  const rows = [];
  while (stmt.step()) rows.push(stmt.getAsObject());
  stmt.free();
  return rows;
}

router.get('/me', auth, (req, res) => {
  const db = getDb();
  const stmt = db.prepare('SELECT uid,nickname,avatar,couple_code,lat,lng,location_updated_at,created_at FROM users WHERE uid = ?');
  stmt.bind([req.uid]);
  const user = rowToObj(stmt);
  if (!user) return res.status(404).json({ error: '用户不存在' });
  res.json(user);
});

router.put('/me', auth, (req, res) => {
  const { nickname, avatar } = req.body;
  const db = getDb();
  if (nickname) db.run(`UPDATE users SET nickname = ? WHERE uid = ?`, [nickname, req.uid]);
  if (avatar)   db.run(`UPDATE users SET avatar   = ? WHERE uid = ?`, [avatar,   req.uid]);
  db.run(`UPDATE users SET updated_at = datetime('now') WHERE uid = ?`, [req.uid]);
  save();

  const stmt = db.prepare('SELECT * FROM users WHERE uid = ?');
  stmt.bind([req.uid]);
  const user = rowToObj(stmt);
  res.json(user);
});

router.post('/location', auth, (req, res) => {
  const { lat, lng } = req.body;
  if (lat == null || lng == null) return res.status(400).json({ error: 'lat/lng 必填' });
  const db = getDb();
  db.run(`UPDATE users SET lat = ?, lng = ?, location_updated_at = datetime('now'), updated_at = datetime('now') WHERE uid = ?`,
    [lat, lng, req.uid]);
  save();

  const meStmt = db.prepare('SELECT couple_code FROM users WHERE uid = ?');
  meStmt.bind([req.uid]);
  const me = rowToObj(meStmt);

  if (me?.couple_code) {
    const partnerStmt = db.prepare('SELECT uid,nickname,lat,lng FROM users WHERE couple_code = ? AND uid != ?');
    partnerStmt.bind([me.couple_code, req.uid]);
    const partner = rowToObj(partnerStmt);
    return res.json({ success: true, partner });
  }
  res.json({ success: true });
});

router.get('/partner', auth, (req, res) => {
  const db = getDb();
  const meStmt = db.prepare('SELECT couple_code FROM users WHERE uid = ?');
  meStmt.bind([req.uid]);
  const me = rowToObj(meStmt);
  if (!me?.couple_code) return res.json(null);

  const partnerStmt = db.prepare('SELECT uid,nickname,avatar,lat,lng,location_updated_at FROM users WHERE couple_code = ? AND uid != ?');
  partnerStmt.bind([me.couple_code, req.uid]);
  const partner = rowToObj(partnerStmt);
  res.json(partner || null);
});

module.exports = router;
