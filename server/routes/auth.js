const express = require('express');
const bcrypt = require('bcryptjs');
const User = require('../models/user');

const router = express.Router();

router.get('/test', (req, res) => res.json({ ok: true }));

// REGISTO (robusto + normaliza email)
router.post('/register', async (req, res) => {
  try {
    console.log('--- REGISTER REQUEST ---');
    console.log('Body:', req.body);

    let { nome, email, password, localidade, dataNascimento, nif } = req.body || {};

    // normalizar
    email = typeof email === 'string' ? email.trim().toLowerCase() : email;
    nome = typeof nome === 'string' ? nome.trim() : nome;

    if (!nome || !email || !password) {
      console.log('REGISTER FAIL: missing fields');
      return res.status(400).json({ ok: false, msg: 'Campos obrigatórios em falta' });
    }

    const emailRegex = /^[^@]+@[^@]+\.[^@]+$/;
    if (!emailRegex.test(email)) {
      console.log('REGISTER FAIL: invalid email format:', email);
      return res.status(400).json({ ok: false, msg: 'E-mail inválido' });
    }

    // procura por email normalizado
    const exists = await User.findOne({ email }).lean();
    console.log('User findOne result:', exists ? 'found' : 'not found');

    if (exists) {
      return res.status(400).json({ ok: false, msg: 'Email já existe' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const user = new User({
      nome,
      email,
      password: hashedPassword,
      localidade: localidade || '',
      dataNascimento: dataNascimento || '',
      nif: nif || '',
    });

    const saved = await user.save();
    console.log('✅ User saved:', saved._id);

    const userResp = {
      id: saved._id,
      nome: saved.nome,
      email: saved.email,
      localidade: saved.localidade,
      dataNascimento: saved.dataNascimento,
      nif: saved.nif,
    };

    return res.status(201).json({ ok: true, msg: 'Registo efetuado com sucesso', user: userResp });
  } catch (err) {
    console.error('❌ REGISTER ERROR:', err);
    if (err && err.code === 11000) {
      return res.status(400).json({ ok: false, msg: 'Email já existe', detail: err.keyValue });
    }
    return res.status(500).json({ ok: false, msg: 'Erro no servidor', error: err.message });
  }
});

// LOGIN (normaliza email igualmente)
router.post('/login', async (req, res) => {
  try {
    let { email, password } = req.body || {};
    email = typeof email === 'string' ? email.trim().toLowerCase() : email;

    if (!email || !password) {
      return res.status(400).json({ ok: false, msg: 'Campos obrigatórios em falta' });
    }

    const user = await User.findOne({ email });
    if (!user) {
      return res.status(401).json({ ok: false, msg: 'Credenciais inválidas' });
    }

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({ ok: false, msg: 'Credenciais inválidas' });
    }

    const userResp = {
      id: user._id,
      nome: user.nome,
      email: user.email,
      localidade: user.localidade,
      dataNascimento: user.dataNascimento,
      nif: user.nif,
    };

    return res.status(200).json({ ok: true, msg: 'Login com sucesso', user: userResp });
  } catch (err) {
    console.error('❌ LOGIN ERROR:', err);
    return res.status(500).json({ ok: false, msg: 'Erro no servidor', error: err.message });
  }
});

// GET USER
router.get('/user/:email', async (req, res) => {
  try {
    const email = req.params.email?.trim().toLowerCase();
    const user = await User.findOne({ email }).select('-password').lean();
    if (!user) return res.status(404).json({ ok: false, msg: 'Utilizador não encontrado' });
    return res.json({ ok: true, user });
  } catch (err) {
    console.error('❌ GET USER ERROR:', err);
    return res.status(500).json({ ok: false, msg: 'Erro no servidor', error: err.message });
  }
});

module.exports = router;