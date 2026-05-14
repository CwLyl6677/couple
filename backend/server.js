require('dotenv').config();
const express = require('express');
const http    = require('http');
const { Server } = require('socket.io');
const cors    = require('cors');
const path    = require('path');

// 初始化数据库（异步）
const { initDb } = require('./lib/db');

const authRoutes   = require('./routes/auth');
const userRoutes   = require('./routes/user');
const dateRoutes   = require('./routes/date');
const uploadRoutes = require('./routes/upload');

async function start() {
  await initDb(); // 等待数据库就绪

  const app    = express();
  const server = http.createServer(app);

  // CORS
  app.use(cors({ origin: '*', methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'], allowedHeaders: ['Content-Type', 'Authorization'] }));
  app.use(express.json());
  app.use(express.urlencoded({ extended: true }));

  // 静态文件
  app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

  // 路由
  app.use('/api/auth',   authRoutes);
  app.use('/api/user',   userRoutes);
  app.use('/api/date',   dateRoutes);
  app.use('/api/upload', uploadRoutes);

  // 健康检查
  app.get('/health', (_, res) => res.json({ status: 'ok', time: new Date().toISOString() }));

  // Socket.io
  const io = new Server(server, { cors: { origin: '*', methods: ['GET', 'POST'] }, pingTimeout: 60000 });
  const rooms = {};

  io.on('connection', (socket) => {
    console.log(`🔌 Socket 连接: ${socket.id}`);

    socket.on('join_couple', (couple_code) => {
      if (!couple_code) return;
      socket.join(couple_code);
      if (!rooms[couple_code]) rooms[couple_code] = [];
      if (!rooms[couple_code].includes(socket.id)) rooms[couple_code].push(socket.id);
    });

    socket.on('leave_couple', (couple_code) => {
      socket.leave(couple_code);
      if (rooms[couple_code]) rooms[couple_code] = rooms[couple_code].filter(id => id !== socket.id);
    });

    socket.on('update_location', ({ couple_code, lat, lng, nickname }) => {
      socket.to(couple_code).emit('partner_location', { lat, lng, nickname });
    });

    socket.on('disconnect', () => {
      console.log(`❌ Socket 断开: ${socket.id}`);
      for (const code in rooms) {
        rooms[code] = rooms[code].filter(id => id !== socket.id);
        if (rooms[code].length === 0) delete rooms[code];
      }
    });
  });

  const PORT = process.env.PORT || 3000;
  server.listen(PORT, () => {
    console.log(`🚀 服务器运行在 http://0.0.0.0:${PORT}`);
  });
}

start().catch(console.error);
