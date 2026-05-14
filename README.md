# 🗺️ couple-app - 情侣位置追踪 App

> 两个人、一个服务器、一个 SQLite 数据库，零成本运行。

## 技术栈

| 端 | 技术 |
|---|---|
| 手机 App | Flutter + 高德地图 |
| 后端 | Node.js + Express + Socket.io |
| 数据库 | SQLite（自用够用，无需任何配置） |
| 实时通信 | Socket.io |
| 打包 | GitHub Actions（Android APK + iOS IPA） |

---

## 快速部署（Linux 服务器）

### 方式一：上传代码 + 一键脚本

```bash
# 1. 把 backend 目录上传到服务器
scp -r backend root@你的服务器IP:/opt/couple-app/backend

# 2. SSH 登录服务器，运行部署脚本
ssh root@你的服务器IP
cd /opt/couple-app/backend

# 3. 安装依赖
npm install

# 4. 创建配置文件（修改 JWT_SECRET）
cp .env.example .env
nano .env  # 把 JWT_SECRET 改成一串随机字符

# 5. 启动（用 PM2 保持后台运行）
npm install -g pm2
pm2 start server.js --name couple-app
pm2 startup && pm2 save

# 6. 开放防火墙
ufw allow 3000/tcp
```

### 方式二：懒人脚本（自动安装 Node.js + PM2）
```bash
bash deploy.sh
```
然后手动上传代码。

---

## 配置 App

### 填入服务器地址

编辑 `flutter_app/lib/config.dart`，把 `YOUR_SERVER_IP` 换成服务器 IP：

```dart
class AppConfig {
  static const String baseUrl  = 'http://你的服务器IP:3000';
  static const String socketUrl = 'http://你的服务器IP:3000';
  // 高德地图 Key（去 https://console.amap.com 申请）
  static const String amapKey  = '你的高德地图Key';
}
```

### 高德地图 Key 申请（免费）

1. 打开 https://console.amap.com
2. 注册账号 → 创建应用 → 添加 Key
3. 选「Android 平台 Key」和「iOS 平台 Key」各一个
4. 把 Key 填入 `config.dart` 和 `android/app/src/main/AndroidManifest.xml`

---

## Android 打包（GitHub Actions 云端自动打包）

1. 把代码推送到 GitHub 私有仓库
2. 创建 `.github/workflows/build.yml`（已在项目中）
3. 在 GitHub 仓库 Settings → Secrets 添加：
   - `AMAP_KEY` = 你的高德 Android Key
4. 每次 push 到 main 分支，自动打包 APK，下载 Artifact

---

## iOS 打包（无需 Mac！）

1. 同样用 GitHub Actions 里的 macOS runner 编译 IPA
2. 下载 IPA 文件到 Windows
3. 用 **Sideloadly**（Windows 软件，免费）安装到 iPhone
4. 用自己的 Apple ID 签名，有效期 7 天

Sideloadly 下载：https://sideloadly.eu

> 💡 想365天免重签？花 $99 买个 Apple 开发者账号即可。

---

## 数据文件

数据库文件位置：`backend/data/couple.db`（SQLite 单文件）

查看数据：
```bash
# 用 sqlite3 命令行
sqlite3 backend/data/couple.db ".tables"
sqlite3 backend/data/couple.db "SELECT * FROM users;"
```

备份数据：
```bash
# 直接复制文件即可
cp backend/data/couple.db ~/backup-couple.db
```

---

## 后续开发

- 后端改了 → `pm2 restart couple-app` 或重新上传代码
- 前端改了 → push GitHub → 等 8 分钟自动打包 → 下载安装
- 想热更新（免重装）→ 接入 Shorebird（免费额度够自用）

---

## 目录结构

```
couple-app/
├── backend/
│   ├── server.js          # 入口
│   ├── lib/
│   │   └── db.js          # SQLite 数据库初始化（自动建表）
│   ├── routes/
│   │   ├── auth.js        # 注册/登录
│   │   ├── user.js        # 用户/位置
│   │   ├── date.js        # 约会计划/任务
│   │   └── upload.js      # 头像/文件上传
│   ├── data/              # SQLite 数据库文件（自动生成）
│   ├── uploads/           # 上传文件目录（自动生成）
│   ├── package.json
│   ├── .env.example
│   └── deploy.sh          # 服务器一键部署脚本
├── flutter_app/
│   ├── lib/
│   │   ├── config.dart    # ⚠️ 填服务器IP和高德Key
│   │   └── ...
│   ├── android/app/src/main/AndroidManifest.xml  # ⚠️ 填高德Key
│   └── pubspec.yaml
└── .github/workflows/build.yml  # GitHub Actions 自动打包
```
