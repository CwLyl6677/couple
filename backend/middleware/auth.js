// middleware/auth.js
const jwt = require('jsonwebtoken')

module.exports = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1]
  if (!token) return res.status(401).json({ error: '未授权' })
  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET)
    req.uid = decoded.uid
    next()
  } catch {
    res.status(401).json({ error: 'Token 无效或已过期' })
  }
}
