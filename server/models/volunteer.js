const mongoose = require('mongoose');

const VolunteerSchema = new mongoose.Schema({
  title: { type: String, required: true },
  description: { type: String, required: true },
  imageUrl: { type: String, default: '' }, // URL da imagem (opcional)
  location: { type: String, default: '' },
  date: { type: Date, default: null },
  capacity: { type: Number, default: 0 },
}, {
  collection: 'volunteers',
  timestamps: true,
});

module.exports = mongoose.model('Volunteer', VolunteerSchema);