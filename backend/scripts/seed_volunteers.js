require('dotenv').config();
const mongoose = require('mongoose');
const Volunteer = require('../models/volunteer');

const data = [
  { title: 'Limpar para Respirar', description: 'Ação comunitária de limpeza...', location: 'Parque Central' },
  { title: 'Cultivar a Cidade', description: 'Plantação de árvores e hortas...', location: 'Horta Municipal' },
  { title: 'Ajudar é Partilhar', description: 'Distribuição de refeições...', location: 'Centro Comunitário' }
];

async function run() {
  if (!process.env.MONGO_URI) {
    console.error('MONGO_URI não definida');
    process.exit(1);
  }
  await mongoose.connect(process.env.MONGO_URI);
  try {
    const count = await Volunteer.countDocuments();
    console.log(`Volunteers na BD: ${count}`);
    if (count === 0) {
      const inserted = await Volunteer.insertMany(data);
      console.log('Seed inserido:', inserted.length);
    } else {
      console.log('Já existem dados — não vou inserir seed automaticamente.');
    }
  } catch (err) {
    console.error('Erro no seed:', err);
  } finally {
    mongoose.disconnect();
  }
}

run();