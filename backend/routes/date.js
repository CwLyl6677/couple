const express = require('express');
const jwt     = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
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

function getCoupleCode(uid) {
  const db = getDb();
  const stmt = db.prepare('SELECT couple_code FROM users WHERE uid = ?');
  stmt.bind([uid]);
  if (!stmt.step()) { stmt.free(); return ''; }
  const row = stmt.getAsObject();
  stmt.free();
  return row.couple_code || '';
}

function rowToObj(stmt) {
  if (!stmt.step()) { stmt.free(); return null; }
  const obj = stmt.getAsObject();
  stmt.free();
  return obj;
}

// ── 约会计划 ──

router.get('/plans', auth, (req, res) => {
  const couple_code = getCoupleCode(req.uid);
  if (!couple_code) return res.json([]);
  const db = getDb();
  const stmt = db.prepare('SELECT * FROM date_plans WHERE couple_code = ? ORDER BY created_at DESC');
  stmt.bind([couple_code]);
  const rows = [];
  while (stmt.step()) rows.push(stmt.getAsObject());
  stmt.free();
  res.json(rows);
});

router.post('/plans', auth, (req, res) => {
  const { title, start_date, end_date, creator_name } = req.body;
  if (!title || !start_date) return res.status(400).json({ error: 'title 和 start_date 必填' });
  const couple_code = getCoupleCode(req.uid);
  const plan_id     = uuidv4();
  const db = getDb();

  db.run(`INSERT INTO date_plans (plan_id, couple_code, title, start_date, end_date, creator_uid, creator_name)
    VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [plan_id, couple_code, title, start_date, end_date || '', req.uid, creator_name || '']);
  save();

  const stmt = db.prepare('SELECT * FROM date_plans WHERE plan_id = ?');
  stmt.bind([plan_id]);
  const plan = rowToObj(stmt);
  res.json(plan);
});

router.delete('/plans/:plan_id', auth, (req, res) => {
  const db = getDb();
  db.run('DELETE FROM date_tasks WHERE plan_id = ?', [req.params.plan_id]);
  db.run('DELETE FROM date_plans WHERE plan_id = ? AND creator_uid = ?', [req.params.plan_id, req.uid]);
  save();
  res.json({ success: true });
});

// ── 约会任务 ──

router.get('/tasks/:plan_id', auth, (req, res) => {
  const db = getDb();
  const stmt = db.prepare('SELECT * FROM date_tasks WHERE plan_id = ? ORDER BY created_at ASC');
  stmt.bind([req.params.plan_id]);
  const rows = [];
  while (stmt.step()) {
    const t = stmt.getAsObject();
    t.done = !!t.done; // 0/1 → true/false
    rows.push(t);
  }
  stmt.free();
  res.json(rows);
});

router.post('/tasks', auth, (req, res) => {
  const { plan_id, text, task_date, creator_name } = req.body;
  if (!plan_id || !text) return res.status(400).json({ error: 'plan_id 和 text 必填' });
  const couple_code = getCoupleCode(req.uid);
  const task_id     = uuidv4();
  const db = getDb();

  db.run(`INSERT INTO date_tasks (task_id, plan_id, couple_code, text, task_date, creator_uid, creator_name)
    VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [task_id, plan_id, couple_code, text, task_date || '', req.uid, creator_name || '']);
  save();

  const stmt = db.prepare('SELECT * FROM date_tasks WHERE task_id = ?');
  stmt.bind([task_id]);
  const task = rowToObj(stmt);
  if (task) task.done = !!task.done;
  res.json(task);
});

router.put('/tasks/:task_id/done', auth, (req, res) => {
  const db = getDb();
  const tStmt = db.prepare('SELECT * FROM date_tasks WHERE task_id = ?');
  tStmt.bind([req.params.task_id]);
  const task = rowToObj(tStmt);
  if (!task) return res.status(404).json({ error: '任务不存在' });

  const newDone = task.done ? 0 : 1;
  const done_by = newDone ? req.uid : '';
  const done_time = newDone ? new Date().toISOString().slice(0, 19).replace('T', ' ') : null;

  db.run(`UPDATE date_tasks SET done=?, done_by=?, done_time=?, updated_at=datetime('now') WHERE task_id=?`,
    [newDone, done_by, done_time, req.params.task_id]);
  save();

  const upStmt = db.prepare('SELECT * FROM date_tasks WHERE task_id = ?');
  upStmt.bind([req.params.task_id]);
  const updated = rowToObj(upStmt);
  if (updated) updated.done = !!updated.done;
  res.json(updated);
});

router.delete('/tasks/:task_id', auth, (req, res) => {
  const db = getDb();
  db.run('DELETE FROM date_tasks WHERE task_id = ? AND creator_uid = ?', [req.params.task_id, req.uid]);
  save();
  res.json({ success: true });
});

module.exports = router;
