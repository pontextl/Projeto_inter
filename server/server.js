const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const volunteersRoutes = require('./routes/volunteers'); 
const app = express();

app.use(cors());
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/volunteers', volunteersRoutes);

// rota raiz
app.get('/', (req, res) => res.send('API a funcionar 🚀'));

const mongoUri = process.env.MONGO_URI;
if (!mongoUri) {
  console.error('❌ MONGO_URI não definida no .env');
  process.exit(1);
}

mongoose
  .connect(mongoUri, { useNewUrlParser: true, useUnifiedTopology: true })
  .then(() => {
    console.log('✅ MongoDB ligado');
    const port = process.env.PORT || 3000;
    app.listen(port, () => console.log(`🚀 Servidor a correr na porta ${port}`));
  })
  .catch(err => {
    console.error('❌ Erro MongoDB:', err);
    process.exit(1);
  });