-- =============================================
-- Supabase 数据库建表 SQL
-- 在 Supabase 项目 → SQL Editor 中执行此文件
-- =============================================

-- 用户表
CREATE TABLE IF NOT EXISTS users (
  id          BIGSERIAL PRIMARY KEY,
  uid         TEXT UNIQUE NOT NULL,
  nickname    TEXT NOT NULL,
  avatar      TEXT DEFAULT '',
  couple_code TEXT DEFAULT '',
  lat         DOUBLE PRECISION DEFAULT 0,
  lng         DOUBLE PRECISION DEFAULT 0,
  location_updated_at TIMESTAMPTZ,
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS users_uid_idx ON users(uid);
CREATE INDEX IF NOT EXISTS users_couple_code_idx ON users(couple_code);

-- 约会计划表
CREATE TABLE IF NOT EXISTS date_plans (
  id          BIGSERIAL PRIMARY KEY,
  couple_code TEXT NOT NULL,
  title       TEXT NOT NULL,
  start_date  TEXT NOT NULL,
  end_date    TEXT DEFAULT '',
  creator_uid TEXT NOT NULL,
  creator_name TEXT DEFAULT '',
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS date_plans_couple_code_idx ON date_plans(couple_code);

-- 约会任务表
CREATE TABLE IF NOT EXISTS date_tasks (
  id          BIGSERIAL PRIMARY KEY,
  plan_id     TEXT NOT NULL,
  couple_code TEXT NOT NULL,
  text        TEXT NOT NULL,
  task_date   TEXT DEFAULT '',
  done        BOOLEAN DEFAULT FALSE,
  done_by     TEXT DEFAULT '',
  done_time   TIMESTAMPTZ,
  creator_uid TEXT NOT NULL,
  creator_name TEXT DEFAULT '',
  created_at  TIMESTAMPTZ DEFAULT NOW(),
  updated_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS date_tasks_plan_id_idx ON date_tasks(plan_id);

-- 关闭 Row Level Security（自用App，后端用service_role key直连，不需要RLS）
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
ALTER TABLE date_plans DISABLE ROW LEVEL SECURITY;
ALTER TABLE date_tasks DISABLE ROW LEVEL SECURITY;

-- 完成提示
SELECT 'Supabase 数据库初始化完成 ✅' AS message;
