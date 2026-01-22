const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

mongoose.connect('mongodb+srv://admin:Goncalo2006@cluster0.0cindyf.mongodb.net/?appName=Cluster0');

app.use('/api/auth', require('./routes/auth'));

app.listen(3000, () => console.log('Servidor ligado 🚀'));
