const mongoose = require('mongoose');

module.exports = mongoose.model(
  'User',
  new mongoose.Schema({
    nome: String,
    email: { type: String, unique: true },
    password: String,
    localidade: String,
    dataNascimento: String,
    nif: String,
  })
);
