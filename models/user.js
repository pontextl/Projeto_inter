const mongoose = require('mongoose');

const UserSchema = new mongoose.Schema({
  nome: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  localidade: String,
  dataNascimento: String,
  nif: String,

  voluntarioNumero: {
    type: String,
    unique: true,
  },

  validade: String,

  historico: [
    {
      titulo: String,
      local: String,
      data: String,
    },
  ],
});

module.exports = mongoose.model('User', UserSchema);
