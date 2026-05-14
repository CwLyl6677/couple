const express = require('express');
const multer  = require('multer');
const path    = require('path');
const fs      = require('fs');
const jwt     = require('jsonwebtoken');
const { getDb, save } = require('../lib/db');

const router  = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'couple-app-secret';

const UPLOAD_DIR = path.join(__dirname, '..', 'uploads');
if (!fs.existsSync(UPLOAD_DIR)) fs.mkdirSync(UPLOAD_DIR, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, UPLOAD_DIR),
  filename:    (req, file, cb) => {
    const ext  = path.extname(file.originalname);
    const name = `${Date.now()}-${Math.random().toString(36).slice(2)}${ext}`;
    cb(null, name);
  }
});
const upload = multer({ storage, limits: { fileSize: 5 * 1024 * 1024 } });

function auth(req, res, next) {
  const header = req.headers.authorization;
  if (!header || !header.startsWith('Bearer ')) return res.status(401).json({ error: '未授权' });
  try {
    req.uid = jwt.verify(header.slice(7), JWT_SECRET).uid;
    next();
  } catch {
    res.status(401).json({ error: 'Token 无效' });
  }
}

router.post('/avatar', auth, upload.single('avatar'), (req, res) => {
  if (!req.file) return res.status(400).json({ error: '没有文件' });
  const avatarUrl = `/uploads/${req.file.filename}`;
  const db = getDb();
  db.run('UPDATE users SET avatar = ? WHERE uid = ?', [avatarUrl, req.uid]);
  save();
  res.json({ url: avatarUrl });
});

router.post('/file', auth, upload.single('file'), (req, res) => {
  if (!req.file) return res.status(400).json({ error: '没有文件' });
  res.json({ url: `/uploads/${req.file.filename}`, filename: req.originalname });
});

module.exports = router;
