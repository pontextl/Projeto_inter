const express = require('express');
const bcrypt = require('bcryptjs');
const User = require('../models/user');

const router = express.Router();

// Teste de conectividade
router.get('/test', (req, res) => {
  console.log('✅ Test endpoint chamado');
  return res.json({ ok: true, msg: 'Servidor a funcionar' });
});

// REGISTO MELHORADO
router.post('/register', async (req, res) => {
  try {
    console.log('━'.repeat(60));
    console.log('=== REGISTER REQUEST ===');
    console.log('Timestamp:', new Date().toISOString());
    console.log('Body:', JSON.stringify(req.body, null, 2));
    console.log('━'.repeat(60));

    let { nome, email, password, localidade, dataNascimento, nif } = req.body || {};

    // Normalizar email
    email = typeof email === 'string' ? email.trim().toLowerCase() : email;
    nome = typeof nome === 'string' ? nome.trim() : nome;

    // Validar campos obrigatórios
    if (!nome || !email || !password) {
      console.log('❌ REGISTER FAIL: missing fields');
      console.log('nome:', nome ? '✓' : '✗');
      console.log('email:', email ? '✓' : '✗');
      console.log('password:', password ? '✓' : '✗');
      return res.status(400).json({ ok: false, msg: 'Campos obrigatórios em falta' });
    }

    // Validar formato do email
    const emailRegex = /^[^@]+@[^@]+\.[^@]+$/;
    if (!emailRegex.test(email)) {
      console.log('❌ REGISTER FAIL: invalid email format:', email);
      return res.status(400).json({ ok: false, msg: 'E-mail inválido' });
    }

    console.log('🔍 Verificando se email já existe na BD...');
    console.log('Email a procurar:', email);
    
    // Verificar se email existe (case-insensitive)
    const exists = await User.findOne({ 
      email: { $regex: new RegExp(`^${email}$`, 'i') } 
    }).lean();
    
    console.log('Resultado da pesquisa:', exists ? '❌ Email EXISTE' : '✅ Email DISPONÍVEL');
    
    if (exists) {
      console.log('User existente:', {
        id: exists._id,
        email: exists.email,
        nome: exists.nome
      });
      return res.status(400).json({ 
        ok: false, 
        msg: 'Este email já está registado. Use outro email ou faça login.' 
      });
    }

    console.log('🔐 Hashing password...');
    const hashedPassword = await bcrypt.hash(password, 10);
    console.log('✅ Password hasheada com sucesso');

    console.log('💾 Criando novo utilizador...');
    const user = new User({
      nome,
      email,
      password: hashedPassword,
      localidade: localidade || '',
      dataNascimento: dataNascimento || '',
      nif: nif || '',
    });

    console.log('💾 Salvando utilizador na BD...');
    const saved = await user.save();
    console.log('✅ User saved successfully!');
    console.log('User ID:', saved._id);
    console.log('Email:', saved.email);

    const userResp = {
      id: saved._id,
      nome: saved.nome,
      email: saved.email,
      localidade: saved.localidade,
      dataNascimento: saved.dataNascimento,
      nif: saved.nif,
    };

    console.log('━'.repeat(60));
    console.log('✅ REGISTO BEM SUCEDIDO');
    console.log('━'.repeat(60));

    return res.status(201).json({ 
      ok: true, 
      msg: 'Registo efetuado com sucesso', 
      user: userResp 
    });
    
  } catch (err) {
    console.error('━'.repeat(60));
    console.error('❌ REGISTER ERROR');
    console.error('Error name:', err.name);
    console.error('Error code:', err.code);
    console.error('Error message:', err.message);
    console.error('Full error:', err);
    console.error('━'.repeat(60));
    
    // Erro de duplicate key (11000)
    if (err.code === 11000) {
      const field = Object.keys(err.keyPattern || {})[0] || 'email';
      return res.status(400).json({ 
        ok: false, 
        msg: `Este ${field} já está em uso. Por favor, use outro.`,
        detail: err.keyValue 
      });
    }
    
    // Erro de validação do Mongoose
    if (err.name === 'ValidationError') {
      const messages = Object.values(err.errors).map(e => e.message);
      return res.status(400).json({ 
        ok: false, 
        msg: messages.join(', ') 
      });
    }
    
    // Erro genérico
    return res.status(500).json({ 
      ok: false, 
      msg: 'Erro no servidor ao criar conta', 
      error: err.message 
    });
  }
});

// LOGIN
router.post('/login', async (req, res) => {
  try {
    console.log('=== LOGIN REQUEST ===');
    console.log('Body:', JSON.stringify(req.body, null, 2));
    console.log('Headers:', req.headers);

    let { email, password } = req.body || {};
    email = typeof email === 'string' ? email.trim().toLowerCase() : email;

    if (!email || !password) {
      console.log('❌ LOGIN FAIL: missing fields');
      return res.status(400).json({ ok: false, msg: 'Campos obrigatórios em falta' });
    }

    console.log('🔍 Procurando utilizador:', email);
    const user = await User.findOne({ email });
    
    if (!user) {
      console.log('❌ LOGIN FAIL: user not found');
      return res.status(401).json({ ok: false, msg: 'Credenciais inválidas' });
    }

    console.log('✅ User encontrado:', user._id);
    console.log('🔐 Verificando password...');
    const isMatch = await bcrypt.compare(password, user.password);
    
    if (!isMatch) {
      console.log('❌ LOGIN FAIL: password mismatch');
      return res.status(401).json({ ok: false, msg: 'Credenciais inválidas' });
    }

    console.log('✅ Password correta');

    const userResp = {
      id: user._id,
      nome: user.nome,
      email: user.email,
      localidade: user.localidade,
      dataNascimento: user.dataNascimento,
      nif: user.nif,
    };

    console.log('✅ LOGIN SUCCESS para:', email);
    return res.status(200).json({ ok: true, msg: 'Login com sucesso', user: userResp });
  } catch (err) {
    console.error('❌ LOGIN ERROR:', err);
    console.error('Stack:', err.stack);
    return res.status(500).json({ ok: false, msg: 'Erro no servidor', error: err.message });
  }
});

module.exports = router;