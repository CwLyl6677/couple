const express = require('express');
const jwt     = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const { getDb, save } = require('../lib/db');

const router  = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'couple-app-secret';

function genCoupleCode() {
  return Math.random().toString(36).slice(2, 8).toUpperCase();
}

router.post('/register', (req, res) => {
  const { nickname, avatar } = req.body;
  if (!nickname) return res.status(400).json({ error: 'nickname 必填' });

  const uid        = uuidv4();
  const couple_code = genCoupleCode();
  const db         = getDb();

  db.run(`INSERT INTO users (uid, nickname, avatar, couple_code) VALUES (?, ?, ?, ?)`,
    [uid, nickname, avatar || '', couple_code]);
  save();

  const token = jwt.sign({ uid }, JWT_SECRET, { expiresIn: '365d' });
  res.json({ token, user: { uid, nickname, avatar: avatar || '', couple_code } });
});

router.post('/login', (req, res) => {
  const { uid } = req.body;
  if (!uid) return res.status(400).json({ error: 'uid 必填' });
  const db = getDb();

  const stmt = db.prepare('SELECT * FROM users WHERE uid = ?');
  stmt.bind([uid]);
  if (!stmt.step()) { stmt.free(); return res.status(404).json({ error: '用户不存在' }); }
  const user = stmt.getAsObject();
  stmt.free();

  const token = jwt.sign({ uid }, JWT_SECRET, { expiresIn: '365d' });
  res.json({ token, user: { uid: user.uid, nickname: user.nickname, avatar: user.avatar, couple_code: user.couple_code, lat: user.lat, lng: user.lng } });
});

router.post('/verify', (req, res) => {
  const auth = req.headers.authorization;
  if (!auth || !auth.startsWith('Bearer ')) return res.status(401).json({ error: '无 Token' });
  try {
    const { uid } = jwt.verify(auth.slice(7), JWT_SECRET);
    const db = getDb();
    const stmt = db.prepare('SELECT uid,nickname,avatar,couple_code FROM users WHERE uid = ?');
    stmt.bind([uid]);
    if (!stmt.step()) { stmt.free(); return res.status(404).json({ error: '用户不存在' }); }
    const user = stmt.getAsObject();
    stmt.free();
    res.json({ valid: true, user });
  } catch {
    res.status(401).json({ error: 'Token 无效' });
  }
});

router.post('/join', (req, res) => {
  const { my_couple_code, partner_code } = req.body;
  if (!my_couple_code || !partner_code) return res.status(400).json({ error: '参数不全' });
  if (my_couple_code !== partner_code) return res.status(400).json({ error: '情侣码不匹配，你们需要用同一个码' });
  res.json({ success: true, couple_code: my_couple_code });
});

module.exports = router;
