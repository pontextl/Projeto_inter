const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const volunteersRoutes = require('./routes/volunteers');
const userRoutes = require('./routes/user');

const app = express();

// CORS configurado para aceitar pedidos do Flutter
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Logging middleware
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// Rotas
app.use('/api/auth', authRoutes);
app.use('/api/volunteers', volunteersRoutes);
app.use('/api/user', userRoutes);

app.get('/', (req, res) => res.send('API a funcionar 🚀'));

// Verificação da MONGO_URI
const mongoUri = process.env.MONGO_URI;
if (!mongoUri) {
  console.error('❌ MONGO_URI não definida no .env');
  process.exit(1);
}

const masked = mongoUri.replace(/\/\/([^:]+):([^@]+)@/, (m, u, p) => `//${u}:*****@`);
console.log('MONGO_URI (masked):', masked);

// Configurações do Mongoose
mongoose.set('strictQuery', false);

// Opções de conexão otimizadas
const mongoOptions = {
  serverSelectionTimeoutMS: 10000, // 10 segundos para selecionar servidor
  socketTimeoutMS: 45000, // 45 segundos para operações
  connectTimeoutMS: 10000, // 10 segundos para conectar
  maxPoolSize: 10,
  minPoolSize: 2,
  retryWrites: true,
  retryReads: true,
};

console.log('🔄 Conectando ao MongoDB...');

mongoose
  .connect(mongoUri, mongoOptions)
  .then(() => {
    console.log('✅ MongoDB conectado com sucesso');
    console.log('📊 Database:', mongoose.connection.name);
    console.log('🌐 Host:', mongoose.connection.host);
    
    const port = process.env.PORT || 3000;
    const host = process.env.HOST || '0.0.0.0';
    
    app.listen(port, host, () => {
      console.log(`🚀 Servidor a correr em http://${host}:${port}`);
      console.log(`📡 Endpoints disponíveis:`);
      console.log(`   - GET  http://${host}:${port}/`);
      console.log(`   - GET  http://${host}:${port}/api/auth/test`);
      console.log(`   - POST http://${host}:${port}/api/auth/register`);
      console.log(`   - POST http://${host}:${port}/api/auth/login`);
    });
  })
  .catch(err => {
    console.error('❌ Erro ao conectar MongoDB:', err.message);
    console.error('Stack completo:', err);
    process.exit(1);
  });

// Event listeners para MongoDB
mongoose.connection.on('connected', () => {
  console.log('✅ Mongoose conectado ao MongoDB');
});

mongoose.connection.on('error', (err) => {
  console.error('❌ Erro de conexão MongoDB:', err);
});

mongoose.connection.on('disconnected', () => {
  console.log('⚠️ Mongoose desconectado do MongoDB');
});

// Graceful shutdown
process.on('SIGINT', async () => {
  console.log('\n⚠️ Encerrando servidor...');
  await mongoose.connection.close();
  console.log('✅ MongoDB desconectado');
  process.exit(0);
});