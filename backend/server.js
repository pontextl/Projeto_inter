const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const volunteersRoutes = require('./routes/volunteers');
const userRoutes = require('./routes/user');

const app = express();

app.use(cors());
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/volunteers', volunteersRoutes);
app.use('/api/user', userRoutes);

app.get('/', (req, res) => res.send('API a funcionar 🚀'));

const mongoUri = process.env.MONGO_URI;
if (!mongoUri) {
  console.error('❌ MONGO_URI não definida no .env');
  process.exit(1);
}

// mostra a URI mascarada para debug (não imprime a password)
const masked = mongoUri.replace(/\/\/([^:]+):([^@]+)@/, (m, u, p) => `//${u}:*****@`);
console.log('MONGO_URI (masked):', masked);

// Mongoose v7 já define defaults — não passar opções removidas
mongoose
  .connect(mongoUri)
  .then(() => {
    console.log('✅ MongoDB ligado');
    const port = process.env.PORT || 3000;
    app.listen(port, () => console.log(`🚀 Servidor a correr na porta ${port}`));
  })
  .catch(err => {
    console.error('❌ Erro MongoDB:', err);
    process.exit(1);
  });