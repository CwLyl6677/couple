// models/DatePlan.js
const mongoose = require('mongoose')

const DatePlanSchema = new mongoose.Schema({
  coupleCode: { type: String, required: true, index: true },
  title: { type: String, required: true },
  startDate: { type: String, required: true },  // 'YYYY-MM-DD'
  endDate: { type: String, default: '' },
  creatorUid: { type: String, required: true },
  creatorName: { type: String, default: '' },
}, { timestamps: true })

const DateTaskSchema = new mongoose.Schema({
  planId: { type: String, required: true, index: true },
  coupleCode: { type: String, required: true },
  text: { type: String, required: true },
  taskDate: { type: String, default: '' },      // 'YYYY-MM-DD'
  done: { type: Boolean, default: false },
  doneBy: { type: String, default: '' },
  doneTime: { type: Date, default: null },
  creatorUid: { type: String, required: true },
  creatorName: { type: String, default: '' },
}, { timestamps: true })

module.exports = {
  DatePlan: mongoose.model('DatePlan', DatePlanSchema),
  DateTask: mongoose.model('DateTask', DateTaskSchema),
}
