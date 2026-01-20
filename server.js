const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const authRoutes = require('./routes/auth');

const app = express();
app.use(cors());
app.use(express.json());

mongoose.connect('mongodb://127.0.0.1:27017/civita');

app.use('/api/auth', authRoutes);

app.listen(3000, () => {
  console.log('Servidor a correr na porta 3000');
});
