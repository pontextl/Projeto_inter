const mongoose = require('mongoose');

const UserSchema = new mongoose.Schema({
  nome: { type: String, required: true },
  email: { type: String, required: true, unique: true }, 
  password: { type: String, required: true },
  localidade: { type: String, default: '' },
  dataNascimento: { type: String, default: '' },
  nif: { type: String, default: '' }, 
}, {
  collection: 'users',
  timestamps: true,
});

module.exports = mongoose.model('User', UserSchema);