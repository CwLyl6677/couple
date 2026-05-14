#!/bin/bash
# =============================================
# 一键部署脚本（Ubuntu/Debian Linux 服务器）
# 在服务器上新建一个 screen 会话，运行此脚本
# 用法：bash <(curl -fsSL https://你的脚本地址/deploy.sh)
# 或：上传到服务器后 bash deploy.sh
# =============================================

set -e

APP_DIR="/opt/couple-app"
PORT=${PORT:-3000}

echo "========== 情侣 App 后端部署 =========="

# 1. 安装 Node.js（如果未安装）
if ! command -v node &>/dev/null; then
  echo "📦 安装 Node.js 18..."
  curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
  apt-get install -y nodejs
fi

node --version
npm --version

# 2. 创建目录
echo "📁 创建应用目录..."
mkdir -p $APP_DIR
cd $APP_DIR

# 3. 拉取代码（把下面替换成你 GitHub 仓库地址）
# 示例：git clone https://github.com/你的用户名/couple-app.git $APP_DIR
# 如果还没上传代码，可以手动用 scp 上传整个 backend 目录：
# scp -r ./backend root@你的服务器IP:/opt/couple-app

# 4. 安装依赖
echo "📦 安装 npm 依赖..."
cd $APP_DIR/backend
npm install

# 5. 创建 .env 文件
if [ ! -f .env ]; then
  echo "⚙️  创建 .env..."
  cat > .env << 'EOF'
JWT_SECRET=你的密钥（修改这里）
PORT=3000
EOF
  echo "⚠️  注意：请编辑 /opt/couple-app/backend/.env 设置 JWT_SECRET"
fi

# 6. 安装 PM2 进程管理器
echo "🚀 安装 PM2..."
npm install -g pm2

# 7. 启动服务
echo "▶️  启动服务..."
pm2 delete couple-app 2>/dev/null || true
pm2 start server.js --name couple-app

# 8. 设置开机自启
pm2 startup
pm2 save

# 9. 开放防火墙端口
echo "🔓 开放防火墙 3000 端口..."
ufw allow 3000/tcp 2>/dev/null || true

echo ""
echo "✅ 部署完成！"
echo "服务地址：http://你的服务器IP:$PORT"
echo ""
echo "常用命令："
echo "  pm2 logs couple-app    - 查看日志"
echo "  pm2 restart couple-app - 重启服务"
echo "  pm2 stop couple-app   - 停止服务"
