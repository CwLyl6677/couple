const initSqlJs = require('sql.js');
const path      = require('path');
const fs        = require('fs');

const DB_DIR  = path.join(__dirname, '..', 'data');
const DB_FILE = path.join(DB_DIR, 'couple.db');

let db = null;

async function initDb() {
  if (!fs.existsSync(DB_DIR)) fs.mkdirSync(DB_DIR, { recursive: true });

  const SQL = await initSqlJs();

  // 读取已有数据库或新建
  let raw = null;
  if (fs.existsSync(DB_FILE)) {
    raw = fs.readFileSync(DB_FILE);
  }

  db = raw ? new SQL.Database(raw) : new SQL.Database();

  // 建表
  db.run(`
    CREATE TABLE IF NOT EXISTS users (
      id                   INTEGER PRIMARY KEY,
      uid                  TEXT UNIQUE NOT NULL,
      nickname             TEXT NOT NULL,
      avatar               TEXT DEFAULT '',
      couple_code          TEXT DEFAULT '',
      lat                  REAL DEFAULT 0,
      lng                  REAL DEFAULT 0,
      location_updated_at  TEXT,
      created_at           TEXT DEFAULT (datetime('now')),
      updated_at           TEXT DEFAULT (datetime('now'))
    )
  `);
  db.run(`CREATE INDEX IF NOT EXISTS idx_users_uid         ON users(uid)`);
  db.run(`CREATE INDEX IF NOT EXISTS idx_users_couple_code ON users(couple_code)`);

  db.run(`
    CREATE TABLE IF NOT EXISTS date_plans (
      id             INTEGER PRIMARY KEY,
      plan_id        TEXT NOT NULL,
      couple_code    TEXT NOT NULL,
      title          TEXT NOT NULL,
      start_date     TEXT NOT NULL,
      end_date       TEXT DEFAULT '',
      creator_uid    TEXT NOT NULL,
      creator_name   TEXT DEFAULT '',
      created_at     TEXT DEFAULT (datetime('now')),
      updated_at     TEXT DEFAULT (datetime('now'))
    )
  `);
  db.run(`CREATE INDEX IF NOT EXISTS idx_plans_couple_code ON date_plans(couple_code)`);

  db.run(`
    CREATE TABLE IF NOT EXISTS date_tasks (
      id             INTEGER PRIMARY KEY,
      task_id        TEXT NOT NULL,
      plan_id        TEXT NOT NULL,
      couple_code    TEXT NOT NULL,
      text           TEXT NOT NULL,
      task_date      TEXT DEFAULT '',
      done           INTEGER DEFAULT 0,
      done_by        TEXT DEFAULT '',
      done_time      TEXT,
      creator_uid    TEXT NOT NULL,
      creator_name   TEXT DEFAULT '',
      created_at     TEXT DEFAULT (datetime('now')),
      updated_at     TEXT DEFAULT (datetime('now'))
    )
  `);
  db.run(`CREATE INDEX IF NOT EXISTS idx_tasks_plan_id     ON date_tasks(plan_id)`);
  db.run(`CREATE INDEX IF NOT EXISTS idx_tasks_couple_code ON date_tasks(couple_code)`);

  save();
  console.log('✅ SQLite 数据库初始化完成，路径:', DB_FILE);
  return db;
}

// 保存到磁盘（每次写操作后调用）
function save() {
  if (!db) return;
  const data = db.export();
  const buf  = Buffer.from(data);
  fs.writeFileSync(DB_FILE, buf);
}

function getDb() { return db; }

module.exports = { initDb, getDb, save };
