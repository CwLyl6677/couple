// models/User.js
const mongoose = require('mongoose')
const { v4: uuidv4 } = require('uuid')

const UserSchema = new mongoose.Schema({
  uid: { type: String, default: () => uuidv4(), unique: true, index: true },
  nickname: { type: String, required: true },
  avatar: { type: String, default: '' },       // 头像 URL
  coupleCode: { type: String, default: '', index: true }, // 情侣配对码
  lat: { type: Number, default: 0 },
  lng: { type: Number, default: 0 },
  locationUpdatedAt: { type: Date, default: null },
}, { timestamps: true })

module.exports = mongoose.model('User', UserSchema)
